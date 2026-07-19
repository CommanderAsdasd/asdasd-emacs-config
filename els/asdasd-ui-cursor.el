(defcustom asdasd-ui-cursor-meow-insert-mode-color "red" "insert mode cursor color")
(defcustom asdasd-ui-cursor-meow-normal-mode-color "purple" "normal mode cursor color")
(defcustom asdasd-ui-cursor-meow-emacs-mode-color "blue" "normal mode cursor color")


(defun asdasd-ui-cursor-meow-mode-check (&optional buffer1 buffer2)
  (cond
   ((eq meow-insert-mode t) (set-cursor-color asdasd-ui-cursor-meow-insert-mode-color))
   ((eq (or meow-normal-mode meow-motion-mode) t) (set-cursor-color asdasd-ui-cursor-meow-normal-mode-color))
   ((eq (and (meow-normal-mode-p) (meow-insert-mode-p)) nil) (set-cursor-color asdasd-ui-cursor-meow-emacs-mode-color))))



(use-package emacs
  :config
  (setq-default cursor-type 'bar)
  (add-hook 'meow-switch-state-hook 'asdasd-ui-cursor-meow-mode-check)
            ;; (add-hook 'meow-normal-mode-hook 'asdasd-ui-cursor-meow-mode-check)
  (blink-cursor-mode 3))

(use-package xhair)
(provide 'asdasd-ui-cursor)
