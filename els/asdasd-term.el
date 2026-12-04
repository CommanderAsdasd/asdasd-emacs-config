(use-package terminal-here
  :custom
  (terminal-here-windows-terminal-command
   (lambda (dir)
     (list "powershell.exe" "-NoProfile" "-NonInteractive"
           "-WindowStyle" "Hidden" "-Command"
           (format
            "Start-Process -FilePath powershell.exe -ArgumentList '-NoExit' -WorkingDirectory '%s' -WindowStyle Normal"
            (replace-regexp-in-string "'" "''" (expand-file-name dir) t t))))))

(use-package term
  :bind (:map term-mode-map
              ("C-c C-j" . term-line-mode)))
