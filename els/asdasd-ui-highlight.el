;; (use-package number-highlight
;;   :config )

(defun asdasd-ui-highlight-region (start end &optional face)
  "Highlight the region between START and END using FACE."
  (interactive (list (region-beginning) (region-end)
                     (read-face-name "highlight with face:")))
  (let ((overlay (make-overlay start end)))
    (overlay-put overlay 'face (or face 'highlight))
    (overlay-put overlay 'asdasd-ui-highlight-region t)))

(defun asdasd-ui-highlight-phrase-region ()
  "highlight-phrase under region"
  (if (region-active-p) ()))


(require 'number-highlight)

(use-package region-occurrences-highlighter)

(use-package highlight-symbol)

(use-package rainbow-delimiters)

(use-package color-identifiers-mode)

(use-package rainbow-blocks-bg
  :straight (:repo "https://github.com/seanirby/rainbow-blocks-bg"))

(use-package idle-highlight-mode
  :config )

(use-package prism
  :config )

(defun my-highlight-error ()
  (font-lock-add-keywords
   nil
   '(("\\<\\([Ee][Rr][Rr][Oo][Rr]\\)\\>" 1 font-lock-warning-face t))))

(add-hook 'prog-mode-hook #'my-highlight-error)
(add-hook 'text-mode-hook #'my-highlight-error)