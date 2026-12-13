;; (require ')

(defun asdasd-code-elisp-refactor-replace-symbol (symbol)
  "replace symbol at point with chosen"
  (interactive (list (symbol-at-point)))
  (erefactor-rename-symbol-in-buffer (symbol-name symbol) (symbol-name (helpful--read-symbol "replace with:" nil nil))))

(use-package erefactor
  :bind ("C-c e R" . erefactor-rename-symbol-in-buffer)
  ("C-c e s" . asdasd-code-elisp-refactor-replace-symbol))



;; (add-hook 'emacs-lisp-mode-hook #'enable-paredit-mode)
(use-package elisp-def
  :bind ("C-c d" . elisp-def))

(use-package doctest
  :straight (:host github :repo "riscy/doctest"))

(use-package elisp-refs)

(use-package elisp-depmap
  :after elisp-refs
  :bind (("C-c M-d" . elisp-depmap-graphviz-digraph)
         ("C-c M-g" . elisp-depmap-graphviz)
         ("C-c M-s" . elisp-depmap-makesummarytable))
  :config ((elisp-depmap-exec-file "~/graphviz2.dot")))


(use-package edebug-inline-result
  :config )



(use-package emacs
  :preface
  (defun asdasd-code-elisp-get-functions-start-with (prefix)
    (interactive "Mprefix:") 
    (let ((name-functions '()))
      (mapatoms (lambda (symbol)
                  (when (and (functionp symbol)
                             (string-prefix-p prefix (symbol-name symbol)))
                    (push symbol name-functions))))
      name-functions))
  :config (delete-selection-mode 1)
  :custom (max-lisp-eval-depth 160000)
  :bind
  ("C-c e r" . 'raise-sexp)
  ("C-M-SPC" . 'mark-sexp)
  ("C-c e b" . elisp-eval-region-or-buffer)
  ("C-c e d" . delete-selection-mode)
  ("C-c e i" . indent-pp-sexp)
  ("C-c e p" . electric-pair-mode)
  ("C-x C-g" . eval-defun)
  ("C-x C-y" . elisp-eval-region-or-buffer))

(defun asdasd-code-elisp-lispy-tick-or-quote ()
  (interactive)
  (if (region-active-p) (lispy-tick current-prefix-arg) (insert "'")))

(use-package lispy
  :config (dotimes (i 10)
            (define-key lispy-mode-map (kbd (format "C-%d" i)) nil))
  :custom (lispy-avy-keys '(107 111 112 39))
  :hook (emacs-lisp-mode . lispy-mode)
  :bind (:map lispy-mode-map-special
              ("\\". self-insert-command)
              '("j" . asdasd-code-elisp-lispy-tick-or-quote)
              ("k" . special-lispy-left)
              ("'" . special-lispy-right)
              ("o" . special-lispy-down)
              ("p" . special-lispy-up)
              ("l" . special-lispy-flow))
  (:map lispy-mode-map
        ("C-1" . nil)))

(use-package inspector
  :config)

(use-package eros
  :config (eros-mode))

(use-package el-search
  :config )

(use-package edit-list
  :config )

(use-package ert)

;; refactor
(use-package emr)

(use-package refactor)

(use-package doctest)

(use-package aggressive-indent)

(provide 'asdasd-code-elisp)
