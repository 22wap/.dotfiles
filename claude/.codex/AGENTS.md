# Instructions globales (Codex, OMP, Antigravity)

## Mémoire persistante (2brain)

La mémoire d'Arthur, partagée par toutes ses machines et tous ses agents, est dans `~/2brain`. **Au début de chaque session, lis `~/2brain/START.md` et applique-le** : quoi charger, où et comment écrire, invariants. Il fait foi ; ce bloc n'est qu'un pointeur.

Si START.md est illisible : ne déploie, ne redémarre et n'arrête rien sans le feu vert explicite d'Arthur (projet + machine), et Eduvia se suit dans la GDP eduplanner, jamais dans Vikunja. S'il est absent (machine pas amorcée), relancer `setup*.sh`.

## Dotfiles

Ce fichier est géré par GNU Stow depuis `~/.dotfiles` (package `claude`,
source : `~/.dotfiles/claude/.codex/AGENTS.md`) ; OMP le lit via
`~/.omp/agent/AGENTS.md` (symlink posé par `setup.sh`, omp n'est pas stowé) et Antigravity via
`~/.gemini/config/AGENTS.md` (symlink du package `antigravity`). Après
modification, commit + push dans `~/.dotfiles` pour synchroniser les autres
machines.
