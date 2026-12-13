;; find rack files and play with vlc

(require 'asdasd-os-path)
(require 'asdasd-ux-media-vcvrack)
(require 'seq)
(require 'subr-x)
(require 'url-util)
(require 'xml)

(defvar es-regexp-file-list '())
(defvar es-regexp-playlist-file nil
  "XSPF playlist produced by the most recent Everything search.")

(defun split-by-newline (string)
  (split-string string "[\r\n]+" t))

(defun es-regexp-write-playlist (files)
  "Write the existing FILES to an XSPF playlist and return its path."
  (let* ((existing (seq-filter #'file-regular-p files))
         (playlist (when existing
                     (make-temp-file
                      (expand-file-name "vlc-play-" (expand-file-name "tmp" user-emacs-directory))
                      nil ".xspf"))))
    (unless existing
      (user-error "None of the %d search results are existing files" (length files)))
    (condition-case err
        (progn
          (let ((coding-system-for-write 'utf-8-unix))
            (with-temp-file playlist
              (insert "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
                      "<playlist version=\"1\" xmlns=\"http://xspf.org/ns/0/\">\n"
                      "<trackList>\n")
              (dolist (file existing)
                (insert "<track><location>"
                        (xml-escape-string
                         (concat "file:///"
                                 (url-hexify-string
                                  (subst-char-in-string ?\\ ?/ (expand-file-name file))
                                  (append '(?/ ?:) url-unreserved-chars))))
                        "</location></track>\n"))
              (insert "</trackList>\n</playlist>\n")))
          playlist)
      (error
       (delete-file playlist)
       (signal (car err) (cdr err))))))

(defun es-regexp-callback (process _event)
  (when (memq (process-status process) '(exit signal))
    (unwind-protect
        (if (zerop (process-exit-status process))
            (let* ((output (with-current-buffer (process-buffer process)
                             (buffer-string)))
                   (files (split-by-newline output))
                   (playlist (es-regexp-write-playlist files)))
              (setq es-regexp-file-list files
                    es-regexp-playlist-file playlist)
              (message "Everything playlist: %s (%d playable of %d results)"
                       playlist (length (seq-filter #'file-regular-p files))
                       (length files)))
          (message "Everything search failed: %s" (string-trim _event)))
      (kill-buffer (process-buffer process)))))

;; (defvar  )

(defun es-search-rack-files (regexp)
  "Search for rack files and generate a VLC playlist."
  (interactive (list (read-regexp "files: default" ".*_[0-9]{12}_[a-zA-Z]{2}.*wav$")))
  (setq es-regexp-file-list nil
        es-regexp-playlist-file nil)
  (make-process
   :name "es-regexp"
   :command (list "es" "-r" regexp)
   :buffer (generate-new-buffer " *es-regexp*")
   :sentinel 'es-regexp-callback))

;; (es-search-rack-files )

(defun vlc-play-files ()
  "Open the playlist produced by `es-search-rack-files' in VLC."
  (interactive)
  (unless (and es-regexp-playlist-file (file-exists-p es-regexp-playlist-file))
    (user-error "No playlist; run es-search-rack-files first"))
  (w32-shell-execute
   "open" asdasd-ux-media-vlc-program
   (format "--no-one-instance \"%s\""
           (subst-char-in-string ?/ ?\\ es-regexp-playlist-file))))


