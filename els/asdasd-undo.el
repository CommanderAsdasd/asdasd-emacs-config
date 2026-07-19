(use-package undo-tree
  :config (global-undo-tree-mode))

(use-package vundo
  :bind* ("С-\\". undo)
  :bind (:map vundo-mode-map
              ("C-b" . vundo-backward)
              ("C-n" . vundo-next)
              ("C-p" . vundo-previous)
              ("C-f" . vundo-forward))
  :bind ("C-M-?" . vundo))

;; (use-package goto-last-change
;;   :bind ("C-M-?" . goto-last-change))
