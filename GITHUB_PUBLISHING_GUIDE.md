# GitHub Publishing Guide
## SQL Made Simple — Push to GitHub from VS Code

**Author: Paul Sentongo**

---

## Prerequisites
- VS Code installed (see VSCODE_SETUP.md)
- Git installed on your machine
- GitHub account at github.com

---

## Step 1: Create the GitHub Repository

1. Go to **github.com** → sign in
2. Click **+** (top right) → **New repository**
3. Fill in:
   - **Repository name:** `sql-made-simple`
   - **Description:** `SQL Made Simple: From Zero to Advanced Data Engineering — by Paul Sentongo`
   - **Visibility:** Public ✅
   - Do NOT check "Add a README" or ".gitignore" (you already have them)
4. Click **Create repository**
5. Copy the HTTPS URL: `https://github.com/paulsentongo/sql-made-simple.git`

---

## Step 2: Open the Terminal in VS Code

Press `` Ctrl+` `` to open the integrated terminal.

---

## Step 3: Initialise Git and Push

```bash
# Configure identity (one-time)
git config --global user.name "Paul Sentongo"
git config --global user.email "your.email@example.com"

# Initialise
git init

# Stage everything
git add .

# First commit
git commit -m "feat: initial release — SQL Made Simple by Paul Sentongo

Complete SQL learning repository:
- 30 chapters from beginner to advanced
- 3 real-world datasets (retail, hospital, banking)
- 5 PDF guides (cheat sheets, joins, interview prep)
- Exercises, solutions, projects
- Docker + SQLite setup
- Python integration examples
- VS Code setup guide"

# Set branch name and connect to GitHub
git branch -M main
git remote add origin https://github.com/paulsentongo/sql-made-simple.git
git push -u origin main
```

---

## Getting a Personal Access Token

If prompted for a password and it fails:

1. GitHub → Settings → Developer Settings → Personal Access Tokens → Tokens (classic)
2. **Generate new token** → Note: `sql-made-simple` → Scope: ✅ **repo**
3. Copy the token — use it as your password when Git asks

---

## Step 4: Ongoing Workflow (VS Code Source Control — no terminal needed)

1. `Ctrl+Shift+G` → Source Control panel
2. Click **+** to stage all changed files
3. Type commit message: `feat: add chapter 09 SQL for analytics`
4. `Ctrl+Enter` to commit
5. Click **↑ sync** button in the status bar to push

---

## Commit Message Conventions

| Prefix | Use For |
|---|---|
| `feat:` | New chapters, datasets, PDFs |
| `fix:` | Corrections to SQL or markdown |
| `docs:` | README, guide updates |
| `chore:` | Setup files, config |

---

## Make Your Repo Discoverable

After pushing, on your GitHub repo page click ⚙️ next to "About":

**Topics to add:**
```
sql  postgresql  sqlite  data-engineering  analytics
learning  tutorial  east-africa  uganda  open-source
```

---

## Troubleshooting

**"Repository not found"** → Check your GitHub username in the URL

**"Permission denied"** → Use HTTPS, not SSH. Or generate SSH keys:
```bash
ssh-keygen -t ed25519 -C "your.email@example.com"
cat ~/.ssh/id_ed25519.pub   # add this key in GitHub → Settings → SSH Keys
```

**"Branch behind origin"** → Run `git pull --rebase origin main` then push again

---

*SQL Made Simple — Paul Sentongo*
