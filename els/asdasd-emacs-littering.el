(require 'asdasd-globals)

(use-package no-littering
  :demand t
  :config
  (setq
   no-littering-var-directory (expand-file-name "var" asdasd-globals-cache-dir)
   no-littering-etc-directory (expand-file-name "etc" asdasd-globals-cache-dir)
   native-compile-target-directory no-littering-var-directory
   custom-file (no-littering-expand-etc-file-name "custom.el")
   bookmark-file (no-littering-expand-var-file-name "bookmark-default.el")
   native-comp-eln-load-path `(,no-littering-var-directory "/snap/emacs/3690/usr/lib/emacs/30.2/native-lisp/"))
  (let ((dir (no-littering-expand-var-file-name "lock-files/")))
    (make-directory dir t)
    (setq lock-file-name-transforms `((".*" ,dir t))))
  (require 'recentf)
  (add-to-list 'recentf-exclude
               (recentf-expand-file-name no-littering-var-directory))
  (add-to-list 'recentf-exclude
               (recentf-expand-file-name no-littering-etc-directory)))

(provide 'asdasd-emacs-littering)
