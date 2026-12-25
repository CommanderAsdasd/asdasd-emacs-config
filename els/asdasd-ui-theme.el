;; (use-package vscode-dark-plus-theme
;;   :config
;;   (load-theme 'vscode-dark-plus t)
;;   (set-frame-font "-outline-Source Code Pro-bold-normal-normal-mono-17-*-*-*-c-*-iso8859-7" nil t))

;; (use-package dracula-theme
;;   :config
 ;;   (load-theme 'dracula t)
;;   (set-frame-font "-outline-Source Code Pro-bold-normal-normal-mono-17-*-*-*-c-*-iso8859-7" nil t)
;;   )



(use-package emacs
  :bind ("C-c C-t" . toggle-theme)
  :config
  (load-theme 'modus-operandi-tinted t)
  (cond 
    ((x-list-fonts "-outline-Consolas-normal-normal-normal-mono-18-*-*-*-c-*-iso10646-1")
     (set-frame-font "-outline-Consolas-normal-normal-normal-mono-18-*-*-*-c-*-iso10646-1" nil t)
     "-outline-Consolas-normal-normal-normal-mono-18-*-*-*-c-*-iso10646-1")
    ((x-list-fonts "-1ASC-Liberation Mono-normal-normal-normal-*-18-*-*-*-m-0-iso10646-1")
     (set-frame-font "-1ASC-Liberation Mono-normal-normal-normal-*-18-*-*-*-m-0-iso10646-1" nil t)
     "-1ASC-Liberation Mono-normal-normal-normal-*-18-*-*-*-m-0-iso10646-1")))


(use-package load-theme-buffer-local)
(provide 'asdasd-ui-theme)