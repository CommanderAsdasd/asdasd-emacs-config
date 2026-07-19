(use-package dired
  :straight nil
  :config (add-hook 'dired-mode-hook 'dired-hide-details-mode)
  :bind (:map dired-mode-map ("C-n" . next-line)))
(defun dired-swap-two-files ()
  "Exchange the names of the two files marked in Dired."
  (interactive)
  (let ((files (dired-get-marked-files)))
    (if (/= (length files) 2)
        (error "Need exactly two files marked")
      (let ((file1 (car files))
            (file2 (cadr files)))
        (rename-file file1 (concat "dired-swap-tmp-" (file-name-nondirectory file1)) t)
        (rename-file file2 file1 t)
        (rename-file (concat "dired-swap-tmp-" (file-name-nondirectory file1)) file2 t)
        (revert-buffer)))))

(use-package dired-filter)

(use-package dired-ranger)

(use-package virtual-dired
  :config )

(use-package dired-toggle-sudo)