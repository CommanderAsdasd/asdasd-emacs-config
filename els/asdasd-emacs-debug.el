(use-package edebug-inline-result)

(use-package debug
  :bind ("C-c C-d e" . toggle-debug-on-error))

(use-package inspector
  :config )

(defvar asdasd-emacs-debug--on-message-triggered nil)

(defun asdasd-emacs-debug-on-message (message)
  "Set debug MESSAGE until first trigger"
  (interactive)
  (customize-set-variable 'debug-on-message message))

;; debug on message advice to remove debug-on-message var after first *Backtrace* buffer appears

  

(provide 'asdasd-emacs-debug)
