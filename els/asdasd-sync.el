(require 'asdasd-code-elisp-function-name)
(require 'seq)
(require 'subr-x)


;; sync emacses across diff platforms

(defcustom asdasd-sync-local-config-dir "/ctxmnt/C5405944@GLOBAL.CORP.SAP/default/C/Users/AleksandrTankovskii(/.emacs.d/" "backup emacs dir on local pc")
(defcustom asdasd-sync-vdi-config-dir "~/.emacs.d" "emacs dir on vdi")
(defcustom asdasd-sync-local-config-dir-ediff "~/.emacs.d.local" "dir of original local machine config")


;; clipboard VDI sync in Sanofo




;; VDI legacy
;; TODO deprecate it to the storage

(defun asdasd-sync-local-to-vdi ()
  (interactive)
  (async-shell-command (format "rsync -ravz --checksum -av %s %s" (shell-quote-argument asdasd-sync-local-config-dir) (shell-quote-argument asdasd-sync-vdi-config-dir)) (format "*%s*" (compile-time-function-name)) (format "*%s*" (compile-time-function-name))))

(defun asdasd-sync-vdi-to-local ()
  (interactive)
  (async-shell-command (format "rsync -ravz --checksum -av %s %s" (shell-quote-argument (file-truename asdasd-sync-vdi-config-dir)) (shell-quote-argument asdasd-sync-local-config-dir)) (format "*%s*" (compile-time-function-name)) (format "*%s*" (compile-time-function-name))))

;; WSL git workaround
;; TODO fix ssh keys for win

(defun asdasd-sync-wsl-emacs-d-push (&optional process-name buffer-name)
  (interactive)
  (let* ((process-name (if process-name process-name (format "*%s*" (compile-time-function-name))))
        (buffer-name process-name))
    (start-process-shell-command process-name buffer-name "wsl -e bash -c \"cd /home/leksandrankovskii/.emacs.d; git push --set-upstream origin autowork\"")))


(defun asdasd-sync-wsl-emacs-d-fetch ()
  (interactive)
  (let ((process-name (format "*%s*" (compile-time-function-name)))
        (buffer-name process-name))
    (start-process-shell-command process-name buffer-name "wsl -e bash -c \"cd /home/leksandrankovskii/.emacs.d; git fetch\"" "*wsl-push*" "*wsl-push*")))

(defun asdasd-sync-magit-ediff-compare-current-file ()
  (interactive)
  (magit-ediff-compare "linux-work-vdi" nil buffer-file-truename buffer-file-truename))

;; merging tools

(defun asdasd-sync-ediff-compare-with-local-config ()
  "simple comparer of same config file between config instances"
  (interactive)
  (let ((path-from-config-dir-root (replace-regexp-in-string ".*emacs\.d.*?/" "" (buffer-file-name))))
    (ediff-files buffer-file-name (expand-file-name path-from-config-dir-root asdasd-sync-local-config-dir-ediff))))

;; Automatic configuration backup.  Only saved files are included.
(defcustom asdasd-sync-interval 1200
  "Seconds between configuration commits and push attempts."
  :type 'integer :group 'emacs)

(defcustom asdasd-sync-use-wsl-ssh (eq system-type 'windows-nt)
  "Use WSL's ssh for Git processes started by this Emacs."
  :type 'boolean :group 'emacs)

(defvar asdasd-sync--timer nil)
(defvar asdasd-sync--push-process nil)
(defconst asdasd-sync--paths '("els" "init.el" "early-init.el"))

(defun asdasd-sync--git (&rest args)
  "Run Git with ARGS in the configuration directory, logging output."
  (let ((default-directory user-emacs-directory))
    (apply #'process-file "git" nil (get-buffer-create "*asdasd-sync*") nil args)))

(defun asdasd-sync--stage-saved-file ()
  "Stage the current saved configuration file."
  (when (and buffer-file-name
             (not (file-remote-p buffer-file-name)))
    (let* ((root (file-name-as-directory (expand-file-name user-emacs-directory)))
           (file (expand-file-name buffer-file-name))
           (relative (file-relative-name file root)))
      (when (or (member relative '("init.el" "early-init.el"))
                (string-prefix-p "els/" relative))
        (condition-case err
            (unless (zerop (asdasd-sync--git "add" "--" relative))
              (message "Config staging failed; see *asdasd-sync*"))
          (error (message "Config staging failed: %s" (error-message-string err))))))))

(defun asdasd-sync--push-sentinel (process event)
  (when (memq (process-status process) '(exit signal))
    (unless (and (eq (process-status process) 'exit)
                 (zerop (process-exit-status process)))
      (message "Config push failed (%s); see *asdasd-sync*" (string-trim event)))))

(defun asdasd-sync-commit-config ()
  "Commit saved configuration files and push the current branch.
Changes outside the configured paths are not included in the commit."
  (interactive)
  (unless (process-live-p asdasd-sync--push-process)
    (condition-case err
        (let* ((default-directory user-emacs-directory)
               (paths (seq-filter (lambda (path) (file-exists-p path))
                                  asdasd-sync--paths))
               (add (apply #'asdasd-sync--git "add" "-A" "--" paths)))
          (unless (zerop add) (error "Git add failed"))
          (let ((changed (apply #'asdasd-sync--git "diff" "--cached" "--quiet" "--" paths)))
            (cond
             ((= changed 1)
              (unless (zerop (apply #'asdasd-sync--git "commit" "--only" "-m"
                                    (format-time-string "Config backup %Y-%m-%d %H:%M:%S")
                                    "--" paths))
                (error "Git commit failed")))
             ((not (zerop changed)) (error "Git diff failed"))))
          ;; Disable SSH prompts for the unattended push; failures are retried.
          (let ((process-environment (copy-sequence process-environment)))
            (setenv "GIT_TERMINAL_PROMPT" "0")
            (when asdasd-sync-use-wsl-ssh
              (setenv "GIT_SSH_COMMAND" "wsl.exe -e ssh -o BatchMode=yes"))
            (setq asdasd-sync--push-process
                  (make-process :name "asdasd-sync-push" :buffer "*asdasd-sync*"
                                :command '("git" "push") :noquery t
                                :sentinel #'asdasd-sync--push-sentinel))))
      (error (message "Config sync failed: %s; see *asdasd-sync*"
                      (error-message-string err))))))

(defun asdasd-sync-start ()
  "Enable save-time staging and periodic configuration backup."
  (interactive)
  (when asdasd-sync-use-wsl-ssh
    ;; Magit and other Git processes inherit this, including outside this repo.
    (setenv "GIT_SSH_COMMAND" "wsl.exe -e ssh"))
  (add-hook 'after-save-hook #'asdasd-sync--stage-saved-file)
  (when (timerp asdasd-sync--timer) (cancel-timer asdasd-sync--timer))
  (setq asdasd-sync--timer
        (run-at-time asdasd-sync-interval asdasd-sync-interval
                     #'asdasd-sync-commit-config)))

(asdasd-sync-start)


(provide 'asdasd-sync)
