import { useState, useEffect } from 'react'
import './App.css'
import EpicHeader from './components/EpicHeader'
import KanbanBoard from './components/KanbanBoard'

function App() {
  const [issues, setIssues] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetch('/data/beads.json')
      .then(res => {
        if (!res.ok) throw new Error('Failed to load data');
        return res.json();
      })
      .then(data => {
        setIssues(data);
        setLoading(false);
      })
      .catch(err => {
        setError(err.message);
        setLoading(false);
      });
  }, []);

  if (loading) {
    return (
      <div className="app">
        <header className="app-header">
          <h1>Beads Task Visualizer</h1>
        </header>
        <main className="loading-container">
          <p>Loading tasks...</p>
        </main>
      </div>
    );
  }

  if (error) {
    return (
      <div className="app">
        <header className="app-header">
          <h1>Beads Task Visualizer</h1>
        </header>
        <main className="error-container">
          <p>Error: {error}</p>
          <p>Run <code>./scripts/export-beads.sh</code> to generate data.</p>
        </main>
      </div>
    );
  }

  return (
    <div className="app">
      <header className="app-header">
        <h1>Beads Task Visualizer</h1>
      </header>
      <main>
        <EpicHeader issues={issues} />
        <KanbanBoard issues={issues} />
      </main>
    </div>
  )
}

export default App
