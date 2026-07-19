;; (use-package async)

(require 'asdasd-os-path)
(require 'asdasd-ux-media-vcvrack)

(defvar es-regexp-file-list)

(defun split-by-newline (string)
  (split-string
             string
             "
"))


(defun es-regexp-callback (process _event)
  (when (eq (process-status process) 'exit)
    (unwind-protect
        (let* ((buffer-string (with-current-buffer (process-buffer process) (buffer-string)))
               (file-list (split-by-newline buffer-string)))
          (setq es-regexp-file-list file-list)
          (kill-buffer (process-buffer process))
          ))))

;; (defvar  )

(defun es-search-rack-files (regexp)
  ""
  (interactive "MRegexp: ")
  (make-process
   :name "es-regexp"
   :command (list "es" "-r" regexp)
   :buffer (generate-new-buffer " *es-regexp*")
   :sentinel 'es-regexp-callback))

;; (es-search-rack-files ".*amen.*_[0-9]{12}_[a-zA-Z]{2}.*wav$")

(defun vlc-play-files ()
  (interactive)
  (asdasd-ux-media-add-utilities-to-path)
  (make-process
   :name "vlc-play"
   :command (append  '("vlc.exe" "--playlist-enqueue") es-regexp-file-list)
   :buffer (generate-new-buffer " *vlc-play*")
 :sentinel 'es-callback))


