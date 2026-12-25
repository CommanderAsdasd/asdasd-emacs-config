(defcustom asdasd-note-denote-temp-sequence-number 12 "where to put journal files")
(require 'asdasd-multifiles)

(setq asdasd-note-denote-link-to-file nil)
(defun asdasd-note-denote-store-link-advice ()
  "store"
  )

(add-hook 'denote-after-new-note-hook 'org-id-get-create 1)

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

(defun asdasd-note-denote-sequence-temp ()
  "create"
  (interactive)
  (denote-sequence-new-child (format "%d" asdasd-note-denote-temp-sequence-number)))

(defun asdasd-note-denote-completing-read-files (prompt initial)
       (completing-read prompt (denote-sequence-get-all-files) nil nil initial))

(defun asdasd-note-denote-howm-template ()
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

(defun asdasd-note-denote-rename-file-using-front-matter ()
  "autorename as front matter if denote file"
  (when (denote-file-is-note-p buffer-file-name) (denote-rename-file-using-front-matter buffer-file-name))
  )

(defun asdasd-note-denote-sequence-find ()
  "Find any file under howm-directory, sorted by Denote sequence."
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



(defun asdasd-note-denote-sequence-reparent-from-temp-to-permanent (&optional from to)
  (interactive (let* ((from (asdasd-note-denote-completing-read-files "reparent file:" (format "===%d " asdasd-note-denote-temp-sequence-number)))
                      (to (asdasd-note-denote-completing-read-files (format "reparent %s to:" from) (format "!===%d " asdasd-note-denote-temp-sequence-number))))
                 (list from to)))
  (denote-sequence-reparent-recursive from to))

(defvar asdasd-note-denote-mass-reparent-parent nil "where to reparent")

(defun asdasd-note-denote-mass-reparent-pick-parent (file)
  "pick parent for reparenting"
  (interactive (list (asdasd-note-denote-completing-read-files "parent:" nil)))
  (setq asdasd-note-denote-mass-reparent-parent file))

(defun asdasd-note-denote-mass-reparent-embark (file)
  "action to reparent to picked parent"
  (unless (or current-prefix-arg asdasd-note-denote-mass-reparent-parent) (call-interactively 'asdasd-note-denote-mass-reparent-pick-parent)
          )
  (denote-sequence-reparent-recursive file asdasd-note-denote-mass-reparent-parent))


(use-package denote
  :demand t
  :hook (dired-mode . denote-dired-mode)
  :bind*
  (
        (""))
  ("C-' s t" . asdasd-note-denote-sequence-temp)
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
  (:map embark-general-map
        ("r" . asdasd-note-denote-embark-reparent)
        ("R" . asdasd-note-denote-mass-reparent-embark))
  (:map embark-general-map
        ("m" . asdasd-multifile-mirror-file))

  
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
  (add-hook 'after-save-hook 'asdasd-note-denote-rename-file-using-front-matter)

  ;; (add-hook 'howm-after-save-hook (lambda () (denote-change-file-type-and-front-matter (buffer-file-name) 'org)))
  (defun asdasd-note-denote-org-node-rename-ignore (orig-fn &rest args)
  (unless (and buffer-file-name
           (fboundp 'denote-file-is-note-p)
           (denote-file-is-note-p buffer-file-name))
    (apply orig-fn args)))

  (advice-add 'org-node-rename-file-by-title :around
              #'asdasd-note-denote-org-node-rename-ignore))


(use-package denote-search)

;; (use-package denote-folgezettel
;;   :straight (:host github :repo "MirkoHernandez/denote-folgezettel"))

(defun asdasd-note-denote-sequence-find-parent ()
  (interactive)
  (denote-sequence-find 'parent))

(defun asdasd-note-denote-sequence-find-all-parents ()
  (interactive)
  (denote-sequence-find 'all-parents))

(defun asdasd-note-denote-sequence-find-children ()
  (interactive)
  (denote-sequence-find 'children))

(defun asdasd-note-denote-sequence-find-all-children ()
  (interactive)
  (denote-sequence-find 'all-children))

(defun asdasd-note-denote-sequence-find-siblings ()
  (interactive)
  (denote-sequence-find 'siblings))

(use-package denote-sequence
  :demand t
  :custom (denote-sequence-scheme 'alphanumeric)
  :bind*
  (:prefix-map asdasd-note-denote-map
               :prefix "C-'"
               ("p" . asdasd-note-denote-sequence-find-parent)
               ("o" . asdasd-note-denote-sequence-find-children)
               ("k" . denote-sequence-find-previous-sibling)
               ("'" . denote-sequence-find-next-sibling)
               )
  (:prefix-map asdasd-note-denote-sequence-prefix-map
               :prefix "C-' s"
               ("t" . asdasd-note-denote-sequence-temp)
               ("d" . denote-sequence-dired)
               ("p" . denote-sequence-new-parent)
               ("R" . denote-sequence-reparent)
               ("r" . denote-sequence-reparent-recursive)
               ("h" . denote-sequence-view-hierarchy)
               ("s" . denote-sequence)
               ("c C" . denote-sequence-new-child)
               ("c c" . denote-sequence-new-child-of-current)
               ("c S" . denote-sequence-new-sibling)
               ("c s" . denote-sequence-new-sibling-of-current))
  (:prefix-map asdasd-note-denote-sequence-find-prefix-map
               :prefix "C-' s f"
               ("f" . asdasd-note-denote-sequence-find)
               ("p" . asdasd-note-denote-sequence-find-parent)
               ("P" . asdasd-note-denote-sequence-find-all-parents)
               ("c" . asdasd-note-denote-sequence-find-children)
               ("C" . asdasd-note-denote-sequence-find-all-children)
               ("s" . asdasd-note-denote-sequence-find-siblings))(:prefix-map asdasd-note-denote-sequence-find-prefix-map
               :prefix "C-' s f"
               ("f" . asdasd-note-denote-sequence-find)
               ("p" . asdasd-note-denote-sequence-find-parent)
               ("P" . asdasd-note-denote-sequence-find-all-parents)
               ("c" . asdasd-note-denote-sequence-find-children)
               ("C" . asdasd-note-denote-sequence-find-all-children)
               ("s" . asdasd-note-denote-sequence-find-siblings)))

;; (use-package denote-agenda
;;   :custom ;; (denote-agenda-include-regexp "collab\\|todo")
;;   :config ;; (denote-agenda-insinuate)
;;   )

(use-package denote-journal)

(use-package denote-silo)

(use-package consult-denote)

(provide  'asdasd-note-denote)