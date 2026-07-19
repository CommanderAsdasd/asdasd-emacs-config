(use-package server
  :config (server-start))



(defun asdasd-ux-os-list-windows-titles ()
    (interactive)
    (let ((shell-file-name "powershell"))
      (completing-read "window" (mapc (lambda (x) (string-trim x)) (split-string (shell-command-to-string
                                                                   "gps | where {$_.MainWindowTitle } | select MainWindowTitle") " *
")))))




(defun asdasd-os-pacman-package-name-normalize (package-name)
  ""
  (replace-regexp-in-string ".*/" "" package-name))

(defun asdasd-os-pacman-filter-advice (&rest args)
  "Filter out the third argument."
  (let* ((args (car args))
         (name (nth 0 args)))
    (setf (nth 0 args) (asdasd-os-pacman-package-name-normalize name))
    args))

(advice-add 'system-packages-uninstall :filter-args #'asdasd-os-pacman-filter-advice)


(use-package system-packages
  :config
  ;; (defvar asdasd-ux-os-system-packages-map (make-sparse-keymap) "")
  (define-prefix-command 'asdasd-ux-os-system-packages-map)
  ;; (define-key asdasd-ux-os-system-packages-map (kbd "a") #'embark-act)
  ;; (define-key asdasd-ux-os-system-packages-map (kbd "d") #'embark-dwim)
  :custom (system-packages-usesudo nil)
  (system-packages-noconfirm t)
  :bind
  (:map asdasd-ux-os-system-packages-map
        ("i" . system-packages-install)
        ("u" . system-packages-uninstall)
        ("s" . system-packages-search))
  (:map embark-region-map        
        ("p" . asdasd-ux-os-system-packages-map)
        )
  (:map embark-identifier-map
        ("p" . asdasd-ux-os-system-packages-map)))

(provide 'asdasd-ux-os)
