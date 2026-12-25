;; Automatic configuration backup.  Only saved files are included.
(defcustom asdasd-sync-git-auto-interval 1200
  "Seconds between configuration commits and push attempts."
  :type 'integer :group 'emacs)

(defcustom asdasd-sync-git-auto-use-wsl-ssh (eq system-type 'windows-nt)
  "Use WSL's ssh for Git processes started by this Emacs."
  :type 'boolean :group 'emacs)

(defvar asdasd-sync-git-auto--timer nil)
(defvar asdasd-sync-git-auto--push-process nil)
(defconst asdasd-sync-git-auto--paths '("els" "init.el" "early-init.el"))

(defun asdasd-sync-git-auto--git (&rest args)
  "Run Git with ARGS in the configuration directory, logging output."
  (let ((default-directory user-emacs-directory))
    (apply #'process-file "git" nil (get-buffer-create "*asdasd-sync-git-auto*") nil args)))

(defun asdasd-sync-git-auto--stage-saved-file ()
  "Stage the current saved configuration file."
  (when (and buffer-file-name
             (not (file-remote-p buffer-file-name)))
    (let* ((root (file-name-as-directory (expand-file-name user-emacs-directory)))
           (file (expand-file-name buffer-file-name))
           (relative (file-relative-name file root)))
      (when (or (member relative '("init.el" "early-init.el"))
                (string-prefix-p "els/" relative))
        (condition-case err
            (unless (zerop (asdasd-sync-git-auto--git "add" "--" relative))
              (message "Config staging failed; see *asdasd-sync-git-auto*"))
          (error (message "Config staging failed: %s" (error-message-string err))))))))

(defun asdasd-sync-git-auto--push-sentinel (process event)
  (when (memq (process-status process) '(exit signal))
    (unless (and (eq (process-status process) 'exit)
                 (zerop (process-exit-status process)))
      (message "Config push failed (%s); see *asdasd-sync-git-auto*" (string-trim event)))))

(defun asdasd-sync-git-auto-commit-config ()
  "Commit saved configuration files and push the current branch.
Changes outside the configured paths are not included in the commit."
  (interactive)
  (unless (process-live-p asdasd-sync-git-auto--push-process)
    (condition-case err
        (let* ((default-directory user-emacs-directory)
               (paths (seq-filter (lambda (path) (file-exists-p path))
                                  asdasd-sync-git-auto--paths))
               (add (apply #'asdasd-sync-git-auto--git "add" "-A" "--" paths)))
          (unless (zerop add) (error "Git add failed"))
          (let ((changed (apply #'asdasd-sync-git-auto--git "diff" "--cached" "--quiet" "--" paths)))
            (cond
             ((= changed 1)
              (unless (zerop (apply #'asdasd-sync-git-auto--git "commit" "--only" "-m"
                                    (format-time-string "Config backup %Y-%m-%d %H:%M:%S")
                                    "--" paths))
                (error "Git commit failed")))
             ((not (zerop changed)) (error "Git diff failed"))))
          ;; Disable SSH prompts for the unattended push; failures are retried.
          (let ((process-environment (copy-sequence process-environment)))
            (setenv "GIT_TERMINAL_PROMPT" "0")
            (when asdasd-sync-git-auto-use-wsl-ssh
              (setenv "GIT_SSH_COMMAND" "wsl.exe -e ssh -o BatchMode=yes"))
            (setq asdasd-sync-git-auto--push-process
                  (make-process :name "asdasd-sync-git-auto-push" :buffer "*asdasd-sync-git-auto*"
                                :command '("git" "push") :noquery t
                                :sentinel #'asdasd-sync-git-auto--push-sentinel))))
      (error (message "Config sync failed: %s; see *asdasd-sync-git-auto*"
                      (error-message-string err))))))

(defun asdasd-sync-git-auto-start ()
  "Enable save-time staging and periodic configuration backup."
  (interactive)
  (when asdasd-sync-git-auto-use-wsl-ssh
    ;; Magit and other Git processes inherit this, including outside this repo.
    (setenv "GIT_SSH_COMMAND" "wsl.exe -e ssh"))
  (add-hook 'after-save-hook #'asdasd-sync-git-auto--stage-saved-file)
  (when (timerp asdasd-sync-git-auto--timer) (cancel-timer asdasd-sync-git-auto--timer))
  (setq asdasd-sync-git-auto--timer
        (run-at-time asdasd-sync-git-auto-interval asdasd-sync-git-auto-interval
                     #'asdasd-sync-git-auto-commit-config)))

(asdasd-sync-git-auto-start)

(provide 'asdasd-sync-git-auto)