(require 'asdasd-ux-config)
(require 'asdasd-ux-completion-consult-embark)


;; (defun asdasd-ux-config-grep-embark-load-file (candidate)
;;   "loads file of ")

(defun asdasd-ux-config-grep-embark-load-file (candidate)
  "Load the Lisp file referenced by grep CANDIDATE.
Relative file names are resolved against `els', the configuration directory."
  ;; (interactive "sGrep candidate: ")
  (let ((candidate (substring-no-properties candidate)))
    (unless (string-match "\\`\\(.+?\\):[0-9]+:" candidate)
      (user-error "Not a grep candidate: %s" candidate))
    (load-file (expand-file-name (match-string 1 candidate) els))))

(use-package emacs
  :after embark
  :custom (embark-general-map asdasd-ux-config-grep-embark-load-file))