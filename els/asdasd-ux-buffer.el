(require 'asdasd-time)

(defun asdasd-ux-buffer-get-current-buffer-process (args)
  ""
  (interactive "P")
  (princ (get-buffer-process (current-buffer))))

(defun asdasd-ux-buffer-copy-as-kill ()
  "copy current buffer"
  (interactive)
  (copy-region-as-kill (point-min) (point-max)))

(defun asdasd-ux-buffer-new-scratch (mode)
  "create scratch of MODE"
  (interactive (list (completing-read "Mode:" (mapcar 'cdr auto-mode-alist))))
  (let ((new-scratch-buffer (generate-new-buffer (format "*scratch-%s*" mode))))
    (with-current-buffer new-scratch-buffer
      (switch-to-buffer new-scratch-buffer)
      (funcall (intern mode)))))

(defun asdasd-ux-buffer-switch-to-buffer-type (prompt initial &optional sources)
  "interface for generic buffer initial prompt"
  (interactive)
  (consult--multi (if sources sources consult-buffer-sources)
                :require-match
                (confirm-nonexistent-file-or-buffer)
                :prompt prompt
                :initial initial
                :history 'consult--buffer-history
                :sort nil))

(defun asdasd-ux-buffer-switch-to-scratch ()
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Scratch buffer: " "*scratch "))


(defun asdasd-ux-buffer-switch-to-indirect ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Indirect buffer: " "::\\|I- "))

(defun asdasd-ux-buffer-switch-to-async-shell-command ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Async shell command buffer: " "* .shell* "))

(defun asdasd-ux-buffer-switch-to-embark ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Embark buffer: " "*embark "))

(defun asdasd-ux-buffer-switch-to-opened-config ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Config buffer: " "^asdasd "))

(defun asdasd-ux-buffer-switch-to-org ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Org buffer:"
                                          (concat "\\\.org " (when current-prefix-arg (asdasd-time-get-date current-prefix-arg)))
                                          '(consult--source-buffer)))


;; (defun asdasd-ux-buffer-switch-to-org ()
;;   ""
;;   (interactive)
;;   (asdasd-ux-buffer-switch-to-buffer-type "Org buffer:" "\\\.org "))

(advice-add 'asdasd-ux-buffer-switch-to-org :before #'asdasd-ux-advice-vertico-sort-alpha)


(defun asdasd-ux-buffer-switch-to-org-src ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Org src buffer:" "Org Src "))

(defun asdasd-ux-buffer-switch-to-babel-sessions ()
  "consult buffers *session*"
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "session:" "* session *"))

(defun asdasd-ux-buffer-switch-to-special ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Special buffers:" "^*"))

(defun asdasd-ux-buffer-switch-to-same-file-type ()
  ""
  (interactive)
  (asdasd-ux-buffer-switch-to-buffer-type "Special buffers:" (concat "." (file-name-extension (buffer-file-name)))))

(use-package emacs
  :custom (confirm-kill-processes nil)
  (use-short-answers t)
  :bind*
  ("C-x k '" . switch-to-minibuffer)
  ("C-x C-y" . revert-buffer)
  ("C-x m" . (lambda () (interactive) (switch-to-buffer-other-window "*Messages*")))
  ("C-x b" . kill-buffer)
  ("C-x k k" . switch-to-buffer)
  ("C-x k K" . switch-to-buffer-other-window)
  ("C-x k s" . asdasd-ux-buffer-switch-to-scratch)
  ("C-x k a" . asdasd-ux-buffer-switch-to-async-shell-command)
  ("C-x k S" . asdasd-ux-buffer-new-scratch)
  ("C-x k i" . asdasd-ux-buffer-switch-to-indirect)
  ("C-x k e" . asdasd-ux-buffer-switch-to-embark)
  ("C-x k m" . asdasd-ux-buffer-switch-to-opened-config)
  ("C-x k o" . asdasd-ux-buffer-switch-to-org)
  ("C-x k O" . asdasd-ux-buffer-switch-to-org-src)
  ("C-x k p" . consult-project-buffer)
  ("C-x k *" . asdasd-ux-buffer-switch-to-special)
  ("C-x k f" . asdasd-ux-buffer-switch-to-same-file-type)
  ("C-x k b" . asdasd-ux-buffer-switch-to-babel-sessions)
  ("C-x k h" . asdasd-ux-buffer-switch-to-howm)
  ("C-x k M" . asdasd-ux-buffer-consult-read-messages-buffer))

;; (global-set-key (kbd "C-x H") 'previous-buffer)
;; (global-set-key (kbd "C-x L") 'next-buffer)
(use-package cbm
  :config )

;; (use-package persp-mode
;;   :config (persp-mode))

(defun asdasd-ux-buffer-consult-read-messages-buffer ()
  "Use `consult-completing-read` to read lines from the *Messages* buffer."
  (interactive)
  (let* ((messages-buffer "*Messages*")
         (vertico-sort-override-function nil)
         (lines (when (get-buffer messages-buffer)
                  (reverse (split-string (with-current-buffer messages-buffer
                                  (buffer-substring-no-properties (point-min) (point-max)))
                                "\n" t)))))
    (when lines
      (let ((selected-line (consult--read lines
                                          :prompt "Select line: "
                                          :sort nil)))
        (when selected-line
          (message "%s" selected-line))))))

;; (use-package eyebrowse
;;   :config (eyebrowse-mode 'toggle))

(use-package activities)

(use-package switch-buffer-functions)

(provide 'asdasd-ux-buffer)
