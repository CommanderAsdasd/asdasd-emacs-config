;; (use-package vscode-dark-plus-theme
;;   :config
;;   (load-theme 'vscode-dark-plus t)
;;   (set-frame-font "-outline-Source Code Pro-bold-normal-normal-mono-17-*-*-*-c-*-iso8859-7" nil t))

;; (use-package dracula-theme
;;   :config
 ;;   (load-theme 'dracula t)
;;   (set-frame-font "-outline-Source Code Pro-bold-normal-normal-mono-17-*-*-*-c-*-iso8859-7" nil t)
;;   )

(defvar asdasd-instance-background-base nil)
(defvar asdasd-instance-background-tint nil)

(defun asdasd-tint-background-for-instance ()
  "Tint the default background subtly according to this Emacs process ID."
  (interactive)
  (require 'color)
  (require 'cl-lib)
  (let* ((current (face-background 'default nil t))
         (base (if (equal current asdasd-instance-background-tint)
                   asdasd-instance-background-base
                 current))
         (rgb (and base (color-name-to-rgb base)))
         (colors '((1.0 0.3 0.3) (1.0 0.7 0.2) (0.4 0.8 0.3)
                   (0.2 0.8 0.8) (0.3 0.4 1.0) (0.8 0.3 0.9)))
         (target (nth (% (emacs-pid) (length colors)) colors)))
    (unless rgb
      (user-error "Cannot determine the default background color"))
    (setq asdasd-instance-background-base base
          asdasd-instance-background-tint
          (apply #'color-rgb-to-hex
                 (append (cl-mapcar (lambda (original tint)
                                      (+ (* 0.94 original) (* 0.06 tint)))
                                    rgb target)
                         '(4))))
    (set-face-background 'default asdasd-instance-background-tint)))

(use-package emacs
  :bind ("C-c C-t" . toggle-theme)
  :config
  (cond
   ((asdasd-os-win-wsl-p)
      (progn
        (load-theme 'tsdh-light t)
        (set-frame-font "-PfEd-DejaVu Sans Mono-regular-normal-normal-*-16-*-*-*-m-0-iso10646-1" nil t)))
   ((straight--windows-os-p)
    (progn
      (load-theme 'modus-operandi-tinted t)
           (set-frame-font "-outline-Consolas-regular-normal-normal-mono-20-*-*-*-c-*-iso10646-1" nil t)
           ))
     ((progn (set-frame-font "-PfEd-DejaVu Sans Mono-regular-normal-normal-*-16-*-*-*-m-0-iso10646-1" nil t)
    (load-theme 'wombat t)))))


(use-package load-theme-buffer-local)
