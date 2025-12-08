import { useState } from 'react';

// Status colors
const STATUS_COLORS = {
  open: '#22c55e',
  in_progress: '#3b82f6',
  blocked: '#ef4444',
  closed: '#6b7280'
};

// Priority colors
const PRIORITY_COLORS = {
  0: '#dc2626',  // Critical
  1: '#f97316',  // High
  2: '#eab308',  // Medium
  3: '#22c55e',  // Low
  4: '#6b7280'   // Lowest
};

export default function TaskCard({ task }) {
  const [expanded, setExpanded] = useState(false);

  const statusColor = STATUS_COLORS[task.status] || STATUS_COLORS.open;
  const priorityColor = PRIORITY_COLORS[task.priority] || PRIORITY_COLORS[2];

  // Check if task has blocking dependencies
  const blockers = task.dependencies?.filter(d => d.dependency_type === 'blocks') || [];
  const isBlocked = blockers.length > 0;

  return (
    <div
      className={`task-card ${expanded ? 'expanded' : ''} ${isBlocked ? 'blocked' : ''}`}
      style={{ borderLeftColor: statusColor }}
      onClick={() => setExpanded(!expanded)}
    >
      <div className="task-header">
        <span className="task-id">{task.id}</span>
        <span className="task-type">{task.issue_type}</span>
        <span
          className="task-priority"
          style={{ backgroundColor: priorityColor }}
          title={`Priority: P${task.priority}`}
        >
          P{task.priority}
        </span>
      </div>

      <h4 className="task-title">{task.title}</h4>

      {task.description && (
        <p className="task-description">{task.description}</p>
      )}

      {isBlocked && (
        <div className="task-blocked-by">
          ⚠ Blocked by: {blockers.map(b => b.id).join(", ")}
        </div>
      )}

      {expanded && (
        <div className="task-details">
          {task.design && (
            <div className="task-section">
              <strong>Design:</strong>
              <pre>{task.design}</pre>
            </div>
          )}

          {task.acceptance_criteria && (
            <div className="task-section">
              <strong>Acceptance Criteria:</strong>
              <pre>{task.acceptance_criteria}</pre>
            </div>
          )}

          {task.notes && (
            <div className="task-section">
              <strong>Notes:</strong>
              <pre>{task.notes}</pre>
            </div>
          )}

          {task.dependencies?.length > 0 && (
            <div className="task-section">
              <strong>Dependencies:</strong>
              <ul className="dependency-list">
                {task.dependencies.map((dep, i) => (
                  <li key={i}>
                    <span className="dep-type">{dep.dependency_type}:</span> {dep.id} - {dep.title}
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>
      )}

      <div className="task-footer">
        <span className="task-expand-hint">
          {expanded ? "▲ Collapse" : "▼ Expand"}
        </span>
      </div>
    </div>
  );
}
