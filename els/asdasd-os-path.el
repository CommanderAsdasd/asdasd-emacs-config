(require 's)

(use-package path-helper)

(defun asdasd-os-path-env-var-examine ()
  "PATH var split onto entries"
  (interactive)
  (let ((vertico-sort-function nil))
    (completing-read "env " (split-string (getenv "PATH") ";")))
  )

(defun asdasd-os-path-win-slash ()
  (with-temp-buffer (insert path)
                      (goto-char (point-min))
                    (while (search-forward "/" nil t)
                      (replace-match "\\" nil t))
                    (buffer-string)))

(defun windize-path (path)
  (with-temp-buffer (insert path)
                      (goto-char (point-min))
                    (while (search-forward "/" nil t)
                      (replace-match "\\" nil t))
                    (s-capitalize (buffer-string))))

(defun asdasd-os-path-windize-region ()
  "turn path to win"
  (interactive)
  (let* ((region (buffer-substring-no-properties (region-beginning) (region-end)))
         (string-path (windize-path region))))
    (delete-region (region-beginning) (region-end))
    (insert string-path))

(defun asdasd-os-path-windize-emacs (&optional path)
  ""
  (interactive "MPath:")
  (let ((return-path (s-capitalize (string-replace "/" "\\" path))))
    (if (interactive-p) (kill-new return-path) return-path)))

(defun asdasd-os-path-de-mingwfy-root (&optional path)
  "appends mingw installation dir to trimmed mingw path"
  (interactive "MPath:")
  (let ((return-path (concat "C:/msys64" path)))
    (if (interactive-p) (kill-new return-path) return-path)))

(defun asdasd-os-path-mingwfy-emacs (&optional path)
  "turn windows emacs format into mingw"
  (interactive "MPath:")
  (let ((return-path (concat "/" (string-replace ":" "" (string-replace "\\" "/" path)))))
    (if (interactive-p) (kill-new return-path) return-path)))


;; (kill-new ( (asdasd-os-path-windize "c:/Users/asdasd/Saved Games/xonotic/data/dlcache")))

(defun asdasd-embark-add-to-path (path)
  "add PATH to env var PATH"
  (asdasd-os-path-add-to-path path))

(defun asdasd-os-path--add-to-path (dir prepend)
  (let* ((path (getenv "PATH"))
         (new-path
          (if prepend
              (concat dir ";" path)
            (concat path ";" dir))))
    (add-to-list 'load-path dir (not prepend))
    ;; (if noset new-path ))
    (setenv "PATH" new-path)))


 ;; [2025-07-05 18:44]+ TODO - make interactive with consult
(defun asdasd-os-path-add-to-path (&optional dir prepend)
  "appends DIR to path. If NOSET then only return resulting path"
  (interactive (list (read-directory-name (format "%s to PATH" (if current-prefix-arg "prepend" "append")))
                     (when current-prefix-arg t)))
  (asdasd-os-path--add-to-path dir prepend))

(defun asdasd-os-path-copy-as-kill ()
  ""
  (interactive)
  (kill-new (getenv "PATH")))



;; (defun asdasd-os-path-current-dir-to-path (dir)
;;   ""
;;   (interactive (list default-directory))
;;   (setenv "PATH" (concat (getenv "PATH") dir)))

(defun asdasd-os-path-cygpath-to-win (&optional path)
  (interactive (list default-directory))
  (let ((path (shell-command-to-string (format "cygpath -w \"%s\"" path))))
    (kill-new path)
    path))

(defun asdasd-os-path-cygpath-to-lin (&optional path)
  (interactive (list default-directory))
  (let ((path (string-chop-newline (shell-command-to-string (format "cygpath \"%s\"" path)))))
    (kill-new path)
    path))


(use-package env
  :straight (:type built-in)
  :bind (:map embark-file-map
              ("p" . asdasd-os-path--add-to-path)))


(provide 'asdasd-os-path)
