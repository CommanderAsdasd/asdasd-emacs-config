(use-package vertico
  :straight t
  :config (vertico-mode)
  :custom (vertico-sort-function 'vertico-sort-history-length-alpha)
  )

(use-package vertico-posframe)

;; marginalia - annotations for completion candidates
(use-package marginalia
  :after vertico
  :straight t
  :config (marginalia-mode))


(use-package vertico-truncate
  :straight (:host github :repo "jdtsmith/vertico-truncate"))

(provide 'asdasd-ui-completion-vertico)