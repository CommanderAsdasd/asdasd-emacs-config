(use-package autobookmarks
  :config (autobookmarks-mode t)
  )

(use-package bookmark
  :type built-in
  :config (advice-add 'bookmark-set :after (lambda (&rest args) (bookmark-save))))
