# VS Code Setup Guide
## SQL Made Simple — Complete Development Environment

**Author: Paul Sentongo**

This guide sets up VS Code as your complete SQL learning and development environment, then walks you through pushing the repository to GitHub from VS Code.

---

## Step 1: Install VS Code

Download from: https://code.visualstudio.com/

Available for Windows, macOS, and Linux — all free.

---

## Step 2: Install Essential Extensions

Open VS Code → press `Ctrl+Shift+X` (or `Cmd+Shift+X` on Mac) to open Extensions.

Install these extensions:

### SQL Extensions
1. **SQLTools** — `mtxr.sqltools`
   - Run SQL queries directly inside VS Code
   - Connect to PostgreSQL, MySQL, SQLite

2. **SQLTools PostgreSQL/MySQL/SQLite drivers**:
   - `mtxr.sqltools-driver-pg` (PostgreSQL)
   - `mtxr.sqltools-driver-mysql` (MySQL)
   - `mtxr.sqltools-driver-sqlite` (SQLite)

3. **SQL Formatter** — `adpyke.codemetrics`
   - Auto-formats your SQL code

### Git Extensions
4. **GitLens** — `eamodio.gitlens`
   - Supercharges Git in VS Code
   - See who changed what, line history, blame

5. **GitHub Pull Requests** — `github.vscode-pull-request-github`
   - Review and create PRs from VS Code

### General Productivity
6. **Prettier** — `esbenp.prettier-vscode`
   - Code formatting

7. **Rainbow CSV** — `mechatroner.rainbow-csv`
   - Makes CSV files colour-coded and readable

8. **Markdown Preview Enhanced** — `shd101wyy.markdown-preview-enhanced`
   - Preview your README and chapter files beautifully

9. **Error Lens** — `usernamehw.errorlens`
   - Shows errors inline in your code

---

## Step 3: Connect to Your Database in VS Code

### For PostgreSQL (SQLTools)

1. Click the SQLTools icon in the left sidebar (database icon)
2. Click **Add new connection**
3. Select **PostgreSQL**
4. Fill in:
   ```
   Connection Name: SQL Made Simple (Local)
   Server:          localhost
   Port:            5432
   Database:        sql_made_simple
   Username:        your_postgres_username
   Password:        your_postgres_password
   ```
5. Click **Test Connection** → should say "Successfully connected"
6. Click **Save Connection**

### For Docker (if using docker-compose)

```
Server:   localhost
Port:     5432
Database: sql_made_simple
Username: paul
Password: learnSQL2024
```

### For SQLite

1. Add new connection → select **SQLite**
2. Database file: point to your `.db` file
3. No username/password needed

---

## Step 4: Run SQL in VS Code

With SQLTools connected:

1. Open any `.sql` file from this repository
2. Right-click → **Run on active connection**
3. Or press `Ctrl+E` to run the selected text
4. Results appear in a panel below

**Tip:** You can also run just a portion of a file. Select the SQL you want, then press `Ctrl+E`.

---

## Step 5: Open the Repository in VS Code

```bash
# Clone the repository (if you haven't yet)
git clone https://github.com/paulsentongo/sql-made-simple.git

# Open in VS Code
code sql-made-simple
```

Or: Open VS Code → File → Open Folder → select `sql-made-simple`

---

## Step 6: Set Up Git in VS Code

### Configure your identity (one-time setup)

Open the VS Code terminal: `Ctrl+`` (backtick)

```bash
git config --global user.name "Paul Sentongo"
git config --global user.email "your.email@example.com"
```

### Connect to GitHub

1. In VS Code, press `Ctrl+Shift+P` → type **GitHub: Sign In**
2. Follow the browser authentication flow
3. VS Code will now have access to your GitHub account

---

## Step 7: Push to GitHub from VS Code

### First-time push

```bash
# In the VS Code terminal:
cd sql-made-simple

# Initialize git (if not done yet)
git init

# Stage all files
git add .

# Commit
git commit -m "feat: initial release — SQL Made Simple by Paul Sentongo"

# Add the remote (replace YOUR_USERNAME)
git remote add origin https://github.com/paulsentongo/sql-made-simple.git

# Push
git branch -M main
git push -u origin main
```

### Using VS Code's Source Control UI (no command line needed!)

1. Click the **Source Control** icon in the left sidebar (branch icon)
2. You'll see all your changed files listed
3. Click **+** next to each file to stage it (or **+** at the top to stage all)
4. Type a commit message in the box at the top
5. Click **✓ Commit**
6. Click **⋯ → Push** to push to GitHub

That's it! No terminal needed.

---

## Step 8: Ongoing Workflow

Every time you add content to the repository:

### Method A: Terminal (recommended for precision)

```bash
# Check what's changed
git status

# Stage your new/modified files
git add 03-filtering-sorting/README.md
git add datasets/hospital/

# Or stage everything
git add .

# Commit with a clear message
git commit -m "feat: add chapter 03 filtering and sorting

- Complete WHERE clause reference
- All operator examples with retail dataset
- 6 practice exercises with solutions
- Business query examples"

# Push to GitHub
git push
```

### Method B: VS Code Source Control Panel

1. **Source Control tab** (left sidebar, Ctrl+Shift+G)
2. See all changed files under "Changes"
3. Click **+** to stage each file
4. Write commit message
5. **Ctrl+Enter** to commit
6. Click **... → Push** or the sync button ↕️ in the bottom status bar

---

## Step 9: Recommended VS Code Settings

Create `.vscode/settings.json` in your repository:

```json
{
  "editor.tabSize": 4,
  "editor.insertSpaces": true,
  "files.eol": "\n",
  "editor.formatOnSave": true,
  "[sql]": {
    "editor.defaultFormatter": "adpyke.codemetrics"
  },
  "[markdown]": {
    "editor.wordWrap": "on",
    "editor.rulers": [100]
  },
  "sqltools.autoOpenSessionFiles": false,
  "git.confirmSync": false,
  "git.autofetch": true
}
```

---

## Step 10: Useful VS Code Keyboard Shortcuts

| Shortcut (Win/Linux) | Shortcut (Mac) | Action |
|---|---|---|
| `Ctrl+`` | `Cmd+`` | Open terminal |
| `Ctrl+Shift+G` | `Cmd+Shift+G` | Open Source Control |
| `Ctrl+Shift+X` | `Cmd+Shift+X` | Open Extensions |
| `Ctrl+P` | `Cmd+P` | Quick file open |
| `Ctrl+Shift+P` | `Cmd+Shift+P` | Command palette |
| `Ctrl+/` | `Cmd+/` | Toggle comment |
| `Alt+Up/Down` | `Option+Up/Down` | Move line up/down |
| `Ctrl+D` | `Cmd+D` | Select next occurrence |
| `Ctrl+E` | `Cmd+E` | Run SQL (SQLTools) |
| `F5` | `F5` | Run/Debug |

---

## Recommended Folder Layout in VS Code Explorer

When you open the repository, VS Code will show the folder tree. Pin these to your workspace for quick access:

- `📁 00-getting-started/` — Start here
- `📁 datasets/retail_store/` — Primary practice dataset
- `📁 cheat-sheets/` — Quick reference
- `📁 exercises/` — Practice problems
- `📁 solutions/` — Check your work

---

## Troubleshooting

**"Git not found" error:**
```bash
# macOS
brew install git

# Ubuntu
sudo apt install git
```

**"Permission denied" when pushing:**
- Go to GitHub Settings → Developer Settings → Personal Access Tokens
- Generate a new token with `repo` permissions
- Use it as your password when prompted

**SQLTools can't connect:**
- Make sure PostgreSQL is running: `pg_isready`
- Docker: make sure containers are up: `docker-compose ps`
- Check your username/password in the connection settings

---

*SQL Made Simple — by Paul Sentongo*
