(use-package premiere-manager
  :demand t
  :straight (:local-repo "d:/vcs/emacs_premiere_manager/"
                         :files ("*.el"))
  :bind (:map embark-file-map
              ("p" . premiere-manager-clip-add)))

(defun asdasd-ux-media-premiere-kill ()
  "kills hidden prem instance without task manager"
  (interactive)
  (let ((shell-file-name "cmd.exe"))
    (switch-to-buffer-other-window (process-buffer (start-process-shell-command (asdasd-ux-text-starize (compile-time-function-name))
                                                                                (asdasd-ux-text-starize (compile-time-function-name))
                                                                                "/C taskkill.exe /IM \"Adobe Premiere Pro.exe\" /f")))))