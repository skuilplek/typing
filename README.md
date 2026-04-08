# Typing practice app — adding your own texts

The app lists practice sources on the home page. Besides **Random Characters**, every option comes from plain text files in the `data/` folder next to `index.php`.

## 1. Create the folder

If `data/` does not exist yet, create it in the project root (same directory as `index.php`).

## 2. Add `.txt` files

- Only files matching `data/*.txt` are picked up (other extensions are ignored).
- Use UTF-8 encoding so special characters display correctly.
- **Each non-empty line** in a file becomes one possible passage. When you start or click **Again**, the app chooses one line at random from that file.
- **Empty lines** are skipped.

Example `data/qwerty_drills.txt`:

```
The quick brown fox jumps over the lazy dog.
Pack my box with five dozen liquor jugs.
Sphinx of black quartz, judge my vow.
```

That file would contribute three different texts; the label on the home page is derived from the filename (see below).

## 3. How names appear on the home page

The button label is the filename without `.txt`, with underscores replaced by spaces, then title-cased. For example:

| File                 | Label shown        |
| -------------------- | ------------------ |
| `qwerty_drills.txt`  | Qwerty Drills      |
| `coding_quotes.txt`  | Coding Quotes      |

## 4. Default progression (`training_*.txt`)

The repo ships ten numbered files in `data/`—`training_01_home_row.txt` through `training_10_mixed_challenge.txt`—that ramp from home-row drills to longer text, numbers, common words, punctuation, and mixed “real world” lines. Work through them in order on the home page; each file contains several lines, and the app picks one at random per round.

## 5. Git and `data/`

Everything under `data/` is ignored except `data/training_*.txt`, so the default set can live in version control while your own `.txt` files stay local unless you change `.gitignore`.

## 6. Running the app

Open the site in a browser and go to `index.php` (or your virtual host’s document root). New `.txt` files under `data/` appear on the home page after a refresh; no code changes are required.
