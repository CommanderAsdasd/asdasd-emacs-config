(use-package speed-type)

(use-package tetris
  :bind (:map tetris-mode-map
              ("k" . tetris-move-left)
              ("'" . tetris-move-right)
              ("o" . tetris-rotate-next)
              ("p" . tetris-rotate-prev)
              ("l" . tetris-move-down)))

(use-package snake
  :bind (:map snake-mode-map
              ("k" . snake-move-left)
              ("'" . snake-move-right)
              ("o" . snake-rotate-next)
              ("p" . snake-rotate-prev)
              ("l" . snake-move-down)))
