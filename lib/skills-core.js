/**
 * Threadwork Skills Core Library
 *
 * Utilities for managing skills with personal and plugin skill directories.
 * Adapted from Superpowers for use with Threadwork workflows.
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

/**
 * Extract YAML frontmatter from a skill file
 * @param {string} content - Raw file content
 * @returns {Object} Parsed frontmatter with name and description
 */
function extractFrontmatter(content) {
  const match = content.match(/^---\n([\s\S]*?)\n---/);
  if (!match) return { name: '', description: '' };

  const yaml = match[1];
  const name = yaml.match(/name:\s*(.+)/)?.[1]?.trim() || '';
  const description = yaml.match(/description:\s*(.+)/)?.[1]?.trim() || '';

  return { name, description };
}

/**
 * Find all skills in a directory (up to 3 levels deep)
 * @param {string} dir - Directory to search
 * @param {string} source - Source type ('personal' or 'threadwork')
 * @returns {Array} Array of skill objects
 */
function findSkillsInDir(dir, source) {
  const skills = [];

  if (!fs.existsSync(dir)) return skills;

  function search(currentDir, depth) {
    if (depth > 3) return;

    const entries = fs.readdirSync(currentDir, { withFileTypes: true });

    for (const entry of entries) {
      const fullPath = path.join(currentDir, entry.name);

      if (entry.isDirectory()) {
        search(fullPath, depth + 1);
      } else if (entry.name === 'SKILL.md') {
        const content = fs.readFileSync(fullPath, 'utf8');
        const { name, description } = extractFrontmatter(content);

        skills.push({
          name: name || path.basename(path.dirname(fullPath)),
          description,
          path: fullPath,
          source
        });
      }
    }
  }

  search(dir, 0);
  return skills;
}

/**
 * Resolve a skill path by name, with shadowing support
 * Personal skills take precedence unless explicitly prefixed with "threadwork:"
 * @param {string} skillName - Name of the skill to find
 * @param {string} personalDir - Personal skills directory
 * @param {string} threadworkDir - Threadwork plugin skills directory
 * @returns {string|null} Path to skill file or null if not found
 */
function resolveSkillPath(skillName, personalDir, threadworkDir) {
  // Check for explicit threadwork: prefix
  if (skillName.startsWith('threadwork:')) {
    const name = skillName.slice('threadwork:'.length);
    const threadworkPath = path.join(threadworkDir, name, 'SKILL.md');
    return fs.existsSync(threadworkPath) ? threadworkPath : null;
  }

  // Personal skills take precedence
  const personalPath = path.join(personalDir, skillName, 'SKILL.md');
  if (fs.existsSync(personalPath)) return personalPath;

  // Fall back to threadwork skills
  const threadworkPath = path.join(threadworkDir, skillName, 'SKILL.md');
  if (fs.existsSync(threadworkPath)) return threadworkPath;

  return null;
}

/**
 * Check if a git repository has unpulled changes
 * @param {string} repoPath - Path to the repository
 * @returns {boolean} True if updates are available
 */
function checkForUpdates(repoPath) {
  try {
    execSync('git fetch --dry-run', {
      cwd: repoPath,
      timeout: 3000,
      stdio: 'pipe'
    });

    const status = execSync('git status -uno', {
      cwd: repoPath,
      timeout: 3000,
      encoding: 'utf8'
    });

    return status.includes('behind');
  } catch {
    // Network failure or timeout - gracefully continue
    return false;
  }
}

/**
 * Strip YAML frontmatter from content
 * @param {string} content - Raw file content
 * @returns {string} Content without frontmatter
 */
function stripFrontmatter(content) {
  return content.replace(/^---\n[\s\S]*?\n---\n*/, '');
}

module.exports = {
  extractFrontmatter,
  findSkillsInDir,
  resolveSkillPath,
  checkForUpdates,
  stripFrontmatter
};
