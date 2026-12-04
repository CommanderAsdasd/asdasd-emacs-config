; (use-package number-highlight
;;   :config )

(require 'number-highlight)
(use-package highlight-symbol)
(use-package rainbow-delimiters)
(use-package color-identifiers-mode)
(use-package region-occurrences-highlighter)

(use-package rainbow-blocks-bg-bg
  :straight (:host github :repo "seanirby/rainbow-blocks-bg"))
 
;; (use-package rainbow-blocks-bg
;;   :straight (:host github :repo "seanirby/rainbow-blocks-bg"))

(use-package idle-highlight-mode
  :config )

(use-package prism
  :config )

(defun asdasd-ui-highlight-region (&optional face)
  (interactive (list (read-face-name "Choose face for highlighting: ")))
  (when (use-region-p)
    (let ((region-text (buffer-substring-no-properties (region-beginning) (region-end))))
      (highlight-phrase region-text (if face face (highlight-symbol-next-color))))))

(defun asdasd-ui-highlight-symbol-or-region-dwim ()
  "if region is active, highlight region"
  (interactive)
  (if (region-active-p) (asdasd-ui-highlight-region) (highlight-symbol)))


(provide 'asdasd-ui-highlight)