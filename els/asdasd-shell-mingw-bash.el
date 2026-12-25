;; set mingw bash as default shell

(use-package simple
  :straight (:type built-in)
  :custom
  (explicit-shell-file-name (executable-find "bash"))
  (shell-command-switch "-c"))


(use-package exec-path-from-shell)

;; (use-package bash-completion
;;    :config (bash-completion-setup))

(defun asdasd-shell-mingw-bash-async-cmd-command (command)
  (interactive "MAsync cmd command: ")
  (let ((shell-file-name "cmd.exe")
        (shell-command-switch "/c"))
    (async-shell-command command)))


;; tried fo fix asdasd-ux-media-embark-ffmpeg-convert-to-mp4 but it's not comint, plain process call
;; (defun my-async-shell-command-cr-to-lf ()
;;   (when (derived-mode-p 'shell-mode 'comint-mode)
;;     (add-hook 'comint-output-filter-functions
;;               (lambda (s)
;;                 (replace-regexp-in-string "\r" "\n" s))
;;               nil t)))

;; (add-hook 'shell-mode-hook #'my-async-shell-command-cr-to-lf)





;; (setq locale-coding-system 'windows-1251)
;; (prefer-coding-system 'windows-1251)
(provide 'asdasd-shell-mingw-bash)