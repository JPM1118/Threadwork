export default function EpicHeader({ issues }) {
  // Find the epic (issue_type === 'epic')
  const epic = issues?.find(i => i.issue_type === 'epic');

  if (!epic) {
    return null;
  }

  // Count tasks (non-epic issues)
  const tasks = issues.filter(i => i.issue_type !== 'epic');
  const completedTasks = tasks.filter(t => t.status === 'closed');
  const progress = tasks.length > 0 ? (completedTasks.length / tasks.length) * 100 : 0;

  return (
    <div className="epic-header">
      <div className="epic-info">
        <span className="epic-id">{epic.id}</span>
        <span className="epic-type">Epic</span>
      </div>

      <h2 className="epic-title">{epic.title}</h2>

      {epic.description && (
        <p className="epic-description">{epic.description}</p>
      )}

      <div className="epic-progress">
        <div className="progress-bar">
          <div
            className="progress-fill"
            style={{ width: `${progress}%` }}
          />
        </div>
        <span className="progress-text">
          {completedTasks.length} / {tasks.length} tasks completed
        </span>
      </div>
    </div>
  );
}
