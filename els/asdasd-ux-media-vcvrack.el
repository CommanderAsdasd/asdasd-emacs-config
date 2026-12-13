(require 'asdasd-os-path)
(require 'asdasd-emacs-api)


(defcustom asdasd-ux-media-vlc-dir "e:/Program Files/VideoLAN/VLC/" "vlc dir")
(defcustom asdasd-ux-media-vlc-program (windize-path "e:/Program Files/VideoLAN/VLC/vlc.exe") "vlc program")

(auto-compression-mode 1)

(add-to-list 'auto-mode-alist '("\\.vcv\\'" . tar-mode))

(setq jka-compr-compression-info-list
      (cl-remove-if
       (lambda (x)
         (and (vectorp x)
              (stringp (aref x 0))
              (string= (aref x 0) "\\.vcv\\'")))
       jka-compr-compression-info-list))

(jka-compr-update)

(defcustom asdasd-ux-media-random-tracks-dir "f:/Rack_tracks/rack tracks 1-5 minutes/" "dir to play")

(defun asdasd-ux-media-vcvrack-find-records ()
  "return list of files belong to rack"
  (seq-take (split-string
             (shell-command-to-string
              "es.exe -r _[0-9]{12}_[a-zA-Z]{2}.*wav$")
             "
")
            3))




(defun asdasd-ux-media-add-utilities-to-path ()
  (asdasd-os-path-add-to-path asdasd-ux-media-vlc-dir)
  (asdasd-os-path-add-to-path "c:/msys64/usr/bin/"))

(defun asdasd-ux-media-vcvrack-play-files (files)
  (asdasd-ux-media-add-utilities-to-path)
  (start-process-shell-command (compile-time-function-name) (compile-time-function-name) (format "vlc --playlist-enqueue %s" (string-replace "\\\\" "\\" (c-concat-separated files " ")))))


(cl-defun asdasd-ux-media-play-random-tracks-from-dir (arg &optional (count 100))
  ""
  (interactive "P")
  (let ((default-directory (if arg (expand-file-name (read-directory-name "Play from dir:")) asdasd-ux-media-random-tracks-dir)))
    (asdasd-os-path-add-to-path asdasd-ux-media-vlc-dir)
    (asdasd-os-path-add-to-path "c:/msys64/usr/bin/")
    (view-buffer-other-window
     (process-buffer (start-process-shell-command (compile-time-function-name) (compile-time-function-name) "ls *wav | sort -R| head -n 100 | xargs vlc --playlist-enqueue ")))))


(cl-defun asdasd-ux-media-play-random-zoom-tracks (arg &optional (count 100))
  ""
  (interactive "P")
  (asdasd-os-path-add-to-path asdasd-ux-media-vlc-dir)
    (asdasd-os-path-add-to-path "c:/msys64/usr/bin/")
    (view-buffer-other-window (process-buffer (start-process-shell-command (compile-time-function-name) (compile-time-function-name) "es \.wav | grep zoom | sort -R| head -n 100 | tr '\n' ' ' | xargs -0 -I {} vlc {}"))))


(cl-defun asdasd-ux-media-encode-rack-track (input-track &optional default-directory-new)
  ""
  (interactive ((lambda (x) (if default-directory-new (setq-local default-directory default-directory-new) (setq-local default-directory asdasd-ux-media-random-tracks-folder)))
                (lambda (x) (read-file-name "Input track:"))))
  (let
      ()
    (start-process-shell-command "encode ranck track" "*encode ranck track*" 
                                 (format "ffmpeg -i '%s' -codec copy -write_id3v2 1 -metadata 'artist=%s' -metadata 'album=%s' '%s'"
                                         (read-string "Artist:" "Precautionary Wizard")
                                         (read-string "Track name:")
                                         (read-file-name "Output file:" nil nil nil)))))

(provide 'asdasd-ux-media-vcvrack)