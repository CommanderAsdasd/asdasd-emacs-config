
(use-package yasnippet
  :custom  (yas-snippet-dirs '("c:/Users/asdasd/AppData/Roaming/.emacs.d/snippets"
                               "d:/vcs/asdasd-emacs-snippets"
                               ))
  :config (yas-global-mode))

(use-package yasnippet-snippets
  :config )

(use-package yasnippet-capf
  :bind ("C-c x" . yasnippet-capf)
  :config
  (add-to-list 'completion-at-point-functions #'yasnippet-capf))

(provide 'asdasd-code-snippet)