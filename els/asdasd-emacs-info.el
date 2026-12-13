


;; (use-package info-rename-buffer 
;;   :config (info-rename-buffer-mode)
;;   )

(use-package info
  :straight (:type built-in)
  :config (add-to-list 'Info-directory-list "d:/vcs/sicp-info/."))

(defun info-multiple ()
  (rename-buffer
   (format "*info %s*"
           (replace-regexp-in-string
            " > " "/"
            (substring-no-properties
             (Info-breadcrumbs) nil -1)))
   'unique))



(add-hook 'Info-selection-hook #'info-multiple)

(use-package helpful
  :bind ("C-h k" . helpful-key))
