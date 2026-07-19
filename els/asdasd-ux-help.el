(require 'asdasd-ux-keys)

(use-package helpful
  :straight t
  ;; :bind ("C-h f" . helpful-function)
  ;; ("C-h v" . helpful-variable)
  ;; ("C-h o" . helpful-symbol)
  ;; ("C-h ," . list-processes))
)

(defun asdasd-ux-help-function-definition ()
  (interactive)
  (xref-find-definitions (symbol-name (helpful--read-symbol "go to symbol definition:" nil nil))))

(defun asdasd-ux-help-key-function-definition ()
  "jumps to definition of key"
  (interactive)
  (xref-find-definitions (asd-ux-keys-read-key-command-name)))

(use-package emacs
  :bind ("C-h" . help-command)
  
  (:map help-map
        ("D" . asdasd-ux-help-function-definition)
        ("K" . asdasd-ux-help-key-function-definition))
  ("i" . consult-info))

(use-package inform)

(provide 'asdasd-ux-help)
