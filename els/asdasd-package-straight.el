;; (defcustom asdasd-package-straight-dir "~/.cache/emacs/" "dir for straight builds")

;; ;; don’t install or build “project”, use Emacs’s built-in version
;; ;; (setq straight-disabled-packages '(project flymake org))


;; (setq straight-base-dir asdasd-package-straight-dir)
;; (setq straight-use-package-by-default t)
;; (setq straight-use-symlinks nil)
;; (setq straight-use-version-specific-build-dir t)


;; ;; install straight.el
;; (defvar bootstrap-version)
;; (let ((bootstrap-file
;;        (expand-file-name "straight/repos/straight.el/bootstrap.el" asdasd-package-straight-dir))
;;       (bootstrap-version 5))
;;   (unless (file-exists-p bootstrap-file)
;;     (with-current-buffer
;;         (url-retrieve-synchronously
;;          "https://raw.githubusercontent.com/raxod502/straight.el/develop/install.el"
;;          'silent 'inhibit-cookies)
;;       (goto-char (point-max))
;;       (eval-print-last-sexp)))
;;   (load bootstrap-file nil 'nomessage))

;; ;; https://shivjm.blog/switching-to-straight-el/
;; ;; (setq straight-build-dir "~/.straight-build")

;; (straight-use-package 'use-package)

;; (use-package straight
;;   :custom
;;   (load-prefer-newer t)
;;   (straight-use-package-by-default t)
;;   (straight-use-symlinks nil))

(defun asdasd-package-straight-load-package (package &optional build)
  "Open PACKAGE's local repository directory.
When BUILD is non-nil visit PACKAGE's build directory."
  (interactive
   (list (straight--select-package "Package" #'straight--installed-p)
         current-prefix-arg))
  (let ((dir (funcall (if build #'straight--build-dir #'straight--repos-dir)
                      (plist-get (gethash package straight--recipe-cache)
                                 :local-repo))))
    (if (file-exists-p dir)
        (mapc 'load-file (directory-files-recursively dir "^[^.].*\.el$" nil))
      (user-error "Directory does not exist: %S" dir))))


(provide 'asdasd-package-straight)
