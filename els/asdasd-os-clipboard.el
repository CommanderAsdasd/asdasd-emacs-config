(defun asdasd-os-clipboard-howm-exchanger-save (candidate)
  "workaround for a broken clipboard - save on focus off"
  ;; (interactive)
  (write-region (if candidate candidate (car kill-ring)) nil (expand-file-name "clipboard" howm-directory))
  (message "saved to clipboard file"))

(defun asdasd-os-clipboard-howm-exchanger-save-last-kill-ring ()
  "workaround for a broken clipboard - save on focus off"
  (interactive)
  (asdasd-os-clipboard-howm-exchanger-save (car kill-ring)))


(defun asdasd-os-clipboard-howm-exchanger-load ()
  "workaround for a broken clipboard - load on focus on"
  (interactive)
  (with-temp-buffer
    (insert-file-contents (expand-file-name "clipboard" howm-directory))
    (kill-new (buffer-string)))
  (message "loaded from clipboard file"))

;; glicthy, manual run is better
;; (add-hook 'focus-out-hook 'asdasd-os-clipboard-howm-exchanger-save)
;; (add-hook 'focus-in-hook 'asdasd-os-clipboard-howm-exchanger-load)

(defun asdasd-os-clipboard-howm-save-path-for-find-file ()
  "write to sync file path witch other instance needs to open"
  (interactive)
  (write-region buffer-file-truename nil (expand-file-name "find-file-sync" howm-directory))
  (message "saved to find-file-sync file"))

(defun asdasd-os-clipboard-howm-load-path-for-find-file ()
  "open path from sync file"
  ;; (interactive)
  (interactive)
  (with-temp-buffer
    (insert-file-contents (expand-file-name "find-file-sync" howm-directory))
    (find-file (buffer-string)))
  (message "loaded path from find-file-sync file"))

(use-package emacs
  :bind ("M-s c s" . asdasd-os-clipboard-howm-exchanger-save-last-kill-ring)
  ("M-s c l" . asdasd-os-clipboard-howm-exchanger-load))

(use-package clipmon
  :bind* ("M-s c m" . clipmon-autoinsert-toggle)
  (:map embark-kill-ring-map
        ("c" . asdasd-os-clipboard-howm-exchanger-save))
  :config (clipmon-mode))

(use-package ox-clip)


(defun asdasd-os-clipboard-paste-image ()
  "Save the Windows clipboard image as PNG and insert an inline Org link."
  (interactive)
  (require 'org)
  (require 'subr-x)
  (unless (eq system-type 'windows-nt)
    (user-error "This command requires Windows"))
  (unless (and (derived-mode-p 'org-mode) buffer-file-name
               (not (file-remote-p buffer-file-name)))
    (user-error "Visit a local Org file first"))
  (barf-if-buffer-read-only)
  (let* ((powershell (or (executable-find "powershell.exe")
                         (user-error "Cannot find powershell.exe")))
         (directory (expand-file-name "images/"
                                      (file-name-directory buffer-file-name)))
         file inserted)
    (make-directory directory t)
    (setq file (make-temp-file
                (expand-file-name (format-time-string "clipboard-%Y%m%d-%H%M%S-")
                                  directory)
                nil ".png"))
    (unwind-protect
        (progn
          (with-temp-buffer
          (let* ((script
                  (concat
                   "$ErrorActionPreference = 'Stop'; "
                   "Add-Type -AssemblyName System.Windows.Forms; "
                   "Add-Type -AssemblyName System.Drawing; "
                   "$image = [System.Windows.Forms.Clipboard]::GetImage(); "
                   "if ($null -eq $image) { throw 'Clipboard contains no image' }; "
                   "try { $image.Save('"
                   (replace-regexp-in-string "'" "''" file t t)
                   "', [System.Drawing.Imaging.ImageFormat]::Png) } "
                   "finally { $image.Dispose() }"))
                 (status
                  (call-process powershell nil t nil
                                "-NoProfile" "-NonInteractive" "-STA"
                                "-EncodedCommand"
                                (base64-encode-string
                                 (encode-coding-string script 'utf-16le) t))))
            (unless (and (equal status 0)
                         (> (file-attribute-size (file-attributes file)) 0))
              (user-error "Could not save clipboard image: %s"
                          (string-trim (buffer-string))))))
          (unless (bolp) (insert "\n"))
          (insert (org-link-make-string
                   (concat "file:" (org-link-escape
                                    (file-relative-name
                                     file (file-name-directory buffer-file-name)))))
                  "\n")
          (setq inserted t)
          (org-display-inline-images))
      (unless inserted
        (when (file-exists-p file) (delete-file file))))))

