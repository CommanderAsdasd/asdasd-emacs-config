;; Pure Emacs solution: fetch title via YouTube oEmbed
(require 'url)
(require 'json)

(defcustom yt-dlp-path (executable-find "yt-dlp") "yt-dlp path")
(defcustom yt-dlp-args "--merge-output-format mp4" "yt-dlp path")

(defun asdasd-ux-media-youtube-yt-dlp-download-video (url &optional section)
  (interactive (list (read-string "Url:") (when current-prefix-arg (format " --download-sections *%s-%s" (read-string "beg:") (read-string "end:")))))
  (view-buffer-other-window (process-buffer (start-process-shell-command "yt-dlp download" "yt-dlp download" (format "%s --cookies-from-browser firefox --js node  %s %s %s" yt-dlp-path yt-dlp-args section url)))))

(defun asdasd-ux-media-youtube-video-title (url)
  "Return the title of the YouTube video at URL using oEmbed JSON."

  (let* ((api (format "https://www.youtube.com/oembed?url=%s&format=json"
                      (url-hexify-string url)))
         (buf (url-retrieve-synchronously api t t 10.0)))
    (unless buf (error "Failed to retrieve oEmbed for %s" url))
    (unwind-protect
        (with-current-buffer buf
          (when current-prefix-arg (write-region (point-min) (point-max) (format "/tmp/youtube-oembed-%x.json" (random #xffffffff))))
          (goto-char (point-min))
          (unless (re-search-forward "\n\n" nil t)
            (error "Bad HTTP response"))
          (let ((json-object-type 'alist)
                (json-array-type 'list)
                (json-key-type 'symbol)
                json-data)
            (setq json-data (json-read))
            (alist-get 'title json-data)))
      (when (buffer-live-p buf) (kill-buffer buf)))))

;; Optional interactive helper that shows it in the minibuffer
(defun asdasd-ux-media-youtube-video-title-echo ()
  "Prompt for a YouTube URL and echo its title."
  (interactive)
  (message "%s" (asdasd-ux-media-youtube-video-title (ffap-url-at-point))))

(defun asdasd-ux-media-youtube-video-title-make-org-link ()
  (interactive)
  (let* ((url (ffap-url-at-point);; (buffer-substring-no-properties (region-beginning) (region-end))
              )
         (title (asdasd-ux-media-youtube-video-title url))
         (link (org-link-make-string url title)))
    (delete-region (region-beginning) (region-end))
    (insert link)
    ))

(defun asdasd-ux-media-youtube-download (video)
  (let ((default-directory "~/Downloads"))
    (async-start-process "yt-dlp-download" "yt-dlp.exe" nil video)))

(use-package emacs
  :bind (:map embark-org-link-map
              ("D" . asdasd-ux-media-youtube-download)))
