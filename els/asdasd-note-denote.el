(defcustom asdasd-note-denote-temp-sequence-number 12 "where to put journal files")

(setq asdasd-note-denote-link-to-file nil)
(defun asdasd-note-denote-store-link-advice ()
  "store"
  )


(defun asdasd-note-denote-add-todo-tag ()
  (interactive)
  (let* ((file (or (buffer-file-name)
                   (user-error "Current buffer does not visit a file")))
         (keywords (denote-extract-keywords-from-path file)))
    (add-to-list 'keywords "todo")
    (denote-rename-file
     file 'keep-current keywords
     'keep-current 'keep-current 'keep-current)))

(add-hook 'denote-after-new-note-hook 'org-id-get-create)
(add-hook 'org-after-todo-state-change-hook 'asdasd-note-denote-add-todo-tag)


;; (add-hook 'denote-after-new-note-hook 'org-insert-link 2)

()

(defun asdasd-note-denote-temp-sequence ()
  "create"
  (interactive)
  (denote-sequence-new-child (format "%d" asdasd-note-denote-temp-sequence-number)))


(defun my-denote-template-howm ()
  "Insert a howm-lkokike first heading with timestamp + title, then the file path."
  (let* ((file (or (buffer-file-name) ""))
         (type (and (stringp file) (denote-filetype-heuristics file)))
         (title (if (and (stringp file) type)

                  ""))
         (id (and (stringp file) (denote-retrieve-filename-identifier file)))
         ;; Denote default ID looks like: YYYYMMDDTHHMMSS
         (ts (if (and (stringp id) (>= (length id) 13))
                 (format "[%s-%s-%s %s:%s]"
                         (substring id 0 4)  (substring id 4 6)  (substring id 6 8)
                         (substring id 9 11) (substring id 11 13))
               (format-time-string "[%Y-%m-%d %H:%M]"))))
    (concat "* " ts " " title "\n"
            ;; " " file "\n"
            )))


(defun asdasd-note-denote-sequence-find ()
  "find any file under howm-directory"
  (interactive)
  (find-file
   (let ((vertico-sort-override-function 'denote-sequence-sort-files))
     (completing-read "denote-sequence"
                      (denote-sequence-get-all-files)
                      nil
                      nil
                      (format "===%s"
                              (or current-prefix-arg
                                  (if (and (buffer-file-name) (denote-retrieve-filename-signature (buffer-file-name)))
                                      (denote-retrieve-filename-signature (buffer-file-name))
                                    "")))))
   ;; (completing-read "howm note: " (directory-files-recursively denote-directory "\.org\\|\.md") nil nil (format "===" denote-sequence-alphanumeric-regexp))
   ))

(defun asdasd-note-denote-embark-sequence-new-child (candidate)
  ""
  (denote-sequence-new-child candidate))

(defun asdasd-note-denote-rename-using-front-matter ()
  "autorename as front matter if denote file"
  (when (denote-file-is-note-p buffer-file-name) (denote-rename-file-using-front-matter buffer-file-name))
  )

(use-package denote
  ;; :config (define-prefix-command 'asdasd-note-denote-sequence-map)
  :hook (dired-mode . denote-dired-mode)
  :bind*
  (
        (""))
  ("C-' s t" . asdasd-note-denote-temp-sequence)
  ("C-' n" . denote-open-or-create)
  ("C-' s R" . denote-sequence-reparent)
  ("C-' s r" . denote-sequence-reparent-recursive)
  ("C-' s d" . denote-sequence-dired)
  ("C-' s p" . denote-sequence-new-parent)
  ("C-' s h" . denote-sequence-view-hierarchy)
  ("C-' s s" . denote-sequence)
  ("C-' s C" . denote-sequence-new-child)
  ("C-' s c" . denote-sequence-new-child-of-current)
  ("C-' s f" . asdasd-note-denote-sequence-find)
  ("C-' s F" . denote-sequence-find)
  ("C-' l" . denote-link)
  ("C-' b" . denote-backlinks)
  ("C-' d" . denote-dired)
  ("C-' g" . denote-grep)
  ("C-' s n f" . denote-rename-file-using-front-matter)
  ("C-' s n r" . denote-rename-file)

  
  :custom
  (denote-rename-confirmations nil)
  (denote-templates
   `((howm . my-denote-template-howm)))
  (denote-use-template 'howm)
  (denote-directory (expand-file-name "~/howm"))
  (denote-dired-directories (list (expand-file-name "~/howm")))
  ;; Automatically rename Denote buffers when opening them so that
  ;; instead of their long file name they have, for example, a literal
  ;; "[D]" followed by the file's title.  Read the doc string of
  ;; `denote-rename-buffer-format' for how to modify this.
  :config
  (denote-rename-buffer-mode 0)
  (add-hook 'after-save-hook 'asdasd-note-denote-rename-using-front-matter)

  ;; (add-hook 'howm-after-save-hook (lambda () (denote-change-file-type-and-front-matter (buffer-file-name) 'org)))
  (defun asdasd-note-denote-org-node-rename-ignore (orig-fn &rest args)
  (unless (and buffer-file-name
           (fboundp 'denote-file-is-note-p)
           (denote-file-is-note-p buffer-file-name))
    (apply orig-fn args)))

  (advice-add 'org-node-rename-file-by-title :around
              #'asdasd-note-denote-org-node-rename-ignore)
  )

(use-package denote-search)

;; (use-package denote-folgezettel
;;   :straight (:host github :repo "MirkoHernandez/denote-folgezettel"))

(use-package denote-sequence
  :custom (denote-sequence-scheme 'alphanumeric))

(use-package consult-denote)

(use-package denote-agenda
  :custom (denote-agenda-include-regexp "collab\\|todo")
  :config (denote-agenda-insinuate))

(use-package denote-journal)

(use-package denote-silo)

(provide  'asdasd-note-denote)