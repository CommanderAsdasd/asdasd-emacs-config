;; -*- lexical-binding: t -*-
;; (use-package mpv
;;   :config )

(require 'asdasd-os-path)
(require 'asdasd-emacs-api)



;; (defcustom asdasd-ux-media-yt-dlp-program "c:/Users/asdasd/Downloads/yt-dlp/yt-dlp.exe" "yt-dlp path")
;; (defcustom asdasd-ux-media-yt-dlp-args "--merge-output-format" "mp4" "yt-dlp path")
(defcustom asdasd-ux-media-vlc-playlist '() "list to play in vlc")



;; (defun asdasd-ux-media-yt-dlp-download (url &optional from to)
;;   (interactive (list (read-string)
;;                      ()))
;;   (start-process (format "*%s*" (compile-time-function-name)) (format "*%s*" (compile-time-function-name)) asdasd-ux-media-yt-dlp-program "--merge-output-format" "mp4" url))



(defun asdasd-ux-media-play-list-in-vlc ()
  (interactive)
  (start-process-shell-command (compile-time-function-name)
                               (asdasd-emacs-api-special-buffer-function-name (compile-time-function-name))
                               (format "vlc --playlist-enqueue %s" (c-concat-separated asdasd-ux-media-vlc-playlist " "))))

;; 

;; (defun asdasd-ux-media-embark-add-to-vlc-playlist (file)
;;   (push (concat "\"" (asdasd-os-path-windize file) "\"") asdasd-ux-media-vlc-playlist))

;; (defun asdasd-ux-media-vlc-playlist-make-empty ()
;;   (interactive)
;;   (customize-set-variable 'asdasd-ux-media-vlc-playlist '()))

(defun asdasd-ux-media-embark-add-to-vlc-playlist (candidate)
  (start-process-shell-command "asdasd-vlc-playlist" "asdasd-vlc-playlist" (format "vlc --one-instance --playlist-enqueue \"%s\"" (windize-path candidate))))


(use-package emacs
  :bind
  (:map embark-file-map
              ("p" . asdasd-ux-media-embark-add-to-vlc-playlist))
  (:map embark-region-map
        ("p" . asdasd-ux-media-embark-add-to-vlc-playlist)))


(defun my-action-ch (key)
  "Single-key action chooser."
  )


(defun asdasd-ux-media-embark-ffmpeg-convert (candidate)
  ""
  (let ((key (read-char-choice
          "Action: mp[3], mp[4], [a]vi, [w]av, [q]uit: "
          '(?3 ?4 ?a ?w ?q)))
        (params (when current-prefix-arg (read-string "params"))))
    (pcase key
    (?3 (asdasd-ux-media-embark-ffmpeg-convert-to-mp3 candidate))
    (?4 (asdasd-ux-media-embark-ffmpeg-convert-to-mp4 candidate))
    (?a (asdasd-ux-media-embark-ffmpeg-convert-to-format candidate "avi" params))
    (?w (asdasd-ux-media-embark-ffmpeg-convert-to-format candidate "wav" params))
    (?q (message "Quitting…")))))

(defun asdasd-ux-media-embark-ffmpeg-convert-to-mp3 (object)
  ""
  (start-process-shell-command (concat "*" (compile-time-function-name) "*") (concat "*" (compile-time-function-name) "*")
                               (format "ffmpeg -i '%s' '%s.mp3'" (expand-file-name object) (expand-file-name object))))

(defun asdasd-ux-media-embark-ffmpeg-convert-to-mp4 (object)
  "Convert OBJECT to MP4, prompting for the output video height."
  (let* ((size (completing-read "Output size: "
                                '("2160p" "1080p" "720p" "480p" "original")
                                nil t nil nil "original"))
         (buffer-process-name (format "*%s*" (compile-time-function-name)))
         (args (append (list "-i" (expand-file-name object))
                       (unless (string= size "original")
                         (list "-vf" (format "scale=-2:%s" (substring size 0 -1))))
                       (list (concat (expand-file-name object) ".mp4")))))
    (switch-to-buffer-other-window
     (process-buffer (apply #'start-process buffer-process-name buffer-process-name "ffmpeg" args)))))

(defun asdasd-ux-media-embark-ffmpeg-convert-to-format (object format &optional params)
  ""
  (view-buffer-other-window (process-buffer (start-process-shell-command (concat "*" (compile-time-function-name) "*") (concat "*" (compile-time-function-name) "-" format "*")
                               (format "ffmpeg -i '%s' '%s.%s'" (expand-file-name object) (expand-file-name object) format)))))

;; (use-package embark
;;   :bind
;;   )

(use-package ffmpeg-utils)

(use-package tracker-mode

  :straight (:host github :repo "defaultxr/tracker-mode"))

(use-package emms)

(use-package osc
  :config )

(provide 'asdasd-ux-media)
