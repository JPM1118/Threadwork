export default function KanbanColumn({ title, tasks, color, children }) {
  return (
    <div className="kanban-column" style={{ borderTopColor: color }}>
      <div className="column-header" style={{ backgroundColor: color + '20' }}>
        <h3>{title}</h3>
        <span className="task-count">{tasks?.length || 0}</span>
      </div>
      <div className="column-content">
        {children}
      </div>
    </div>
  );
}
