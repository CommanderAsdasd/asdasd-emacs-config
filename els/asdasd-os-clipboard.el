(use-package clipmon
  :config (clipmon-mode)
  :bind ("M-s c m" . clipmon-autoinsert-toggle))

(defun asdasd-os-clipboard-save-image (filename)
  "Save the current Windows clipboard image to FILENAME.
Works on Windows by calling PowerShell."
  (interactive
   (list (read-file-name "Save clipboard image to: "
                         nil nil nil
                         (format-time-string "clipboard-%Y%m%d-%H%M%S.png"))))
  (unless (eq system-type 'windows-nt)
    (error "This function only works on Windows"))

  (let* ((file (expand-file-name filename))
         ;; Escape single quotes for PowerShell single-quoted string
         (ps-file (replace-regexp-in-string "'" "''" file))
         (cmd
          (format
           (concat
            "Add-Type -AssemblyName System.Windows.Forms; "
            "Add-Type -AssemblyName System.Drawing; "
            "$img = [Windows.Forms.Clipboard]::GetImage(); "
            "if ($img -eq $null) { exit 2 }; "
            "$bmp = New-Object System.Drawing.Bitmap $img; "
            "$bmp.Save('%s', [System.Drawing.Imaging.ImageFormat]::Png); "
            "$bmp.Dispose()")
           ps-file))
         (exit-code
          (call-process
           "powershell" nil nil nil
           "-NoProfile" "-Sta" "-Command" cmd)))
    (cond
     ((= exit-code 0)
      (message "Saved clipboard image to %s" file))
     ((= exit-code 2)
      (error "Clipboard does not contain an image"))
     (t
      (error "PowerShell failed with exit code %s" exit-code)))))