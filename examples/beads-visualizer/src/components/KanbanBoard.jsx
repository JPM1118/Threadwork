import KanbanColumn from './KanbanColumn';
import TaskCard from './TaskCard';

// Status configuration
const STATUS_CONFIG = {
  open: { label: 'Ready', color: '#22c55e' },
  in_progress: { label: 'In Progress', color: '#3b82f6' },
  blocked: { label: 'Blocked', color: '#ef4444' },
  closed: { label: 'Completed', color: '#6b7280' }
};

// Group issues by status (exclude epics)
function groupByStatus(issues) {
  const groups = {
    open: [],
    in_progress: [],
    blocked: [],
    closed: []
  };

  issues
    .filter(issue => issue.issue_type !== 'epic')
    .forEach(issue => {
      const status = issue.status || 'open';
      if (groups[status]) {
        groups[status].push(issue);
      } else {
        groups.open.push(issue);
      }
    });

  return groups;
}

export default function KanbanBoard({ issues = [] }) {
  const grouped = groupByStatus(issues);

  return (
    <div className="kanban-board">
      {Object.entries(STATUS_CONFIG).map(([status, config]) => (
        <KanbanColumn
          key={status}
          title={config.label}
          tasks={grouped[status]}
          color={config.color}
        >
          {grouped[status].map(task => (
            <TaskCard key={task.id} task={task} />
          ))}
        </KanbanColumn>
      ))}
    </div>
  );
}
