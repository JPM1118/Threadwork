# Beads Task Visualizer - Implementation Plan

**Epic:** Threadwork-x76
**Created:** 2024-12-08
**Status:** Planning

## Overview

Create a React frontend that displays Beads epics and tasks in a Kanban board format. Developers need a visual way to see work status at a glance rather than using CLI commands.

## Task Overview

```
Epic: Threadwork-x76 (Beads Task Visualizer)
├── Task 1: Create Beads data export script (Threadwork-x76.1) - ready
├── Task 2: Build KanbanBoard component (Threadwork-x76.2) - blocked by x76.1
├── Task 3: Build TaskCard component (Threadwork-x76.3) - blocked by x76.2
└── Task 4: Build EpicHeader and integrate (Threadwork-x76.4) - blocked by x76.3
```

## Tasks

### Task 1: Create Beads data export script (Threadwork-x76.1)
**Status:** ready
**Blocked by:** none

**Description:**
Need a way to get Beads data into a format the React app can consume

**What to Build:**
- Create `scripts/export-beads.sh`
- Run `bd --no-daemon show --json` for all issues
- Output to `public/data/beads.json`
- Handle case when no issues exist (empty array)

**Acceptance Criteria:**
- Running `./scripts/export-beads.sh` creates `public/data/beads.json` with valid JSON

---

### Task 2: Build KanbanBoard component (Threadwork-x76.2)
**Status:** blocked
**Blocked by:** Threadwork-x76.1

**Description:**
Main container that fetches data and renders status columns

**What to Build:**
- Create `src/components/KanbanBoard.jsx`
- Create `src/components/KanbanColumn.jsx`
- Fetch `beads.json` on component mount
- Group tasks by status (ready, in_progress, closed, blocked)
- Render a column for each status
- Handle loading and error states

**Acceptance Criteria:**
- KanbanBoard displays 4 columns (Ready, In Progress, Blocked, Completed) and loads data from beads.json

---

### Task 3: Build TaskCard component (Threadwork-x76.3)
**Status:** blocked
**Blocked by:** Threadwork-x76.2

**Description:**
Display individual tasks with expandable details

**What to Build:**
- Create `src/components/TaskCard.jsx`
- Show task title, ID, priority badge, status indicator
- Click to expand and show full details
- Visual indicator for blocked tasks
- Color coding by status

**Acceptance Criteria:**
- TaskCard shows task summary, expands to show full details including design and acceptance criteria

---

### Task 4: Build EpicHeader and integrate all components (Threadwork-x76.4)
**Status:** blocked
**Blocked by:** Threadwork-x76.3

**Description:**
Create epic summary header and wire everything together in App.jsx

**What to Build:**
- Create `src/components/EpicHeader.jsx`
- Update `src/App.jsx` to use all components
- Update `src/App.css` for Kanban styling
- EpicHeader shows epic title, description, progress (X/Y tasks done)

**Acceptance Criteria:**
- Complete visualizer shows epic header with progress bar and Kanban board with styled columns. App is fully functional.

---

## Validation Commands

After all tasks complete, verify with:
- `./scripts/export-beads.sh` - generates data
- `npm run dev` - starts dev server
- Open http://localhost:5173 - visual verification

---
*Generated from Beads. Regenerate with: `bd --no-daemon show Threadwork-x76`*
