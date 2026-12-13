;;; 'asdasd-ux-advice --- advice library -*- lexical-binding: t -*-
;; (require 'vertico)

;; (vertico--define-sort (history alpha) 32 (if (equal % "") 0 (/ (aref % 0) 4)) string< string<)

(defun asdasd-ux-advice-vertico-sort-alpha (fun &rest _args)
  "Advice to modify `my-variable` before `my-function` runs."
  (let ((vertico-sort-override-function #'vertico-sort-alpha))
    (funcall fun)))

(defun asdasd-ux-advice-vertico-sort-history (fun &rest _args)
  "Advice to modify `my-variable` before `my-function` runs."
  (let ((vertico-sort-function #'minibuffer-sort-by-history))
    (funcall fun)))

(defadvice asdasd-ux-advice-read-from-minibuffer
  (around use-region-if-active activate)
  "If the mark is active, return the region text instead of prompting."
  (let ((txt (when (use-region-p)
               (buffer-substring-no-properties (region-beginning) (region-end)))))
    (if txt txt ad-do-it-ad)))



(provide 'asdasd-ux-advice)
