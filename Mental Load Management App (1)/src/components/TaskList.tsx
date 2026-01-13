import { Trash2, Circle, PlayCircle, CheckCircle } from 'lucide-react';
import { Task } from '../App';

interface TaskListProps {
  tasks: Task[];
  onUpdateTask: (id: string, updates: Partial<Task>) => void;
  onDeleteTask: (id: string) => void;
}

export function TaskList({ tasks, onUpdateTask, onDeleteTask }: TaskListProps) {
  // Sort tasks: incomplete first, then by deadline
  const sortedTasks = [...tasks].sort((a, b) => {
    if (a.status === 'completed' && b.status !== 'completed') return 1;
    if (a.status !== 'completed' && b.status === 'completed') return -1;
    return new Date(a.deadline).getTime() - new Date(b.deadline).getTime();
  });

  const cycleStatus = (currentStatus: Task['status']): Task['status'] => {
    if (currentStatus === 'not-started') return 'in-progress';
    if (currentStatus === 'in-progress') return 'completed';
    return 'not-started';
  };

  const getStatusIcon = (status: Task['status']) => {
    if (status === 'not-started') return Circle;
    if (status === 'in-progress') return PlayCircle;
    return CheckCircle;
  };

  const getStatusColor = (status: Task['status']) => {
    if (status === 'not-started') return 'text-slate-400';
    if (status === 'in-progress') return 'text-indigo-500';
    return 'text-green-500';
  };

  const formatDeadline = (deadline: string) => {
    const date = new Date(deadline);
    const now = new Date();
    const diffTime = date.getTime() - now.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays < 0) return { text: 'Overdue', color: 'text-red-600' };
    if (diffDays === 0) return { text: 'Today', color: 'text-orange-600' };
    if (diffDays === 1) return { text: 'Tomorrow', color: 'text-yellow-600' };
    if (diffDays <= 7) return { text: `${diffDays} days`, color: 'text-slate-600' };
    
    return { 
      text: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }), 
      color: 'text-slate-500' 
    };
  };

  return (
    <div className="p-4 pt-6">
      <div className="mb-6">
        <h1 className="text-3xl mb-1 text-slate-800">
          All Tasks
        </h1>
        <p className="text-slate-500">
          Track progress, not guilt
        </p>
      </div>

      {tasks.length === 0 ? (
        <div className="bg-white rounded-2xl shadow-lg p-12 text-center">
          <div className="text-slate-400 text-lg mb-2">No tasks yet</div>
          <div className="text-slate-500 text-sm">Add your first task to get started</div>
        </div>
      ) : (
        <div className="space-y-3">
          {sortedTasks.map(task => {
            const StatusIcon = getStatusIcon(task.status);
            const statusColor = getStatusColor(task.status);
            const deadline = formatDeadline(task.deadline);
            
            const effortColor = {
              light: 'bg-green-500',
              medium: 'bg-yellow-500',
              heavy: 'bg-red-500',
            };

            return (
              <div
                key={task.id}
                className={`bg-white rounded-xl shadow p-4 transition-all ${
                  task.status === 'completed' ? 'opacity-60' : ''
                } ${
                  task.status === 'in-progress' ? 'ring-2 ring-indigo-200' : ''
                }`}
              >
                <div className="flex items-start gap-3">
                  {/* Status Button */}
                  <button
                    onClick={() => onUpdateTask(task.id, { status: cycleStatus(task.status) })}
                    className={`flex-shrink-0 p-1 hover:bg-slate-100 rounded-lg transition-colors ${statusColor}`}
                  >
                    <StatusIcon className="w-6 h-6" />
                  </button>

                  {/* Task Info */}
                  <div className="flex-1 min-w-0">
                    <h3 className={`text-slate-800 mb-1 ${
                      task.status === 'completed' ? 'line-through' : ''
                    }`}>
                      {task.name}
                    </h3>
                    <div className="flex items-center gap-2 flex-wrap">
                      <span className="text-sm text-slate-500">{task.subject}</span>
                      <div className={`w-2 h-2 rounded-full ${effortColor[task.effort]}`} />
                      <span className={`text-sm ${deadline.color}`}>{deadline.text}</span>
                    </div>
                  </div>

                  {/* Delete Button */}
                  <button
                    onClick={() => {
                      if (confirm('Delete this task?')) {
                        onDeleteTask(task.id);
                      }
                    }}
                    className="flex-shrink-0 p-2 hover:bg-red-50 rounded-lg transition-colors text-slate-400 hover:text-red-600"
                  >
                    <Trash2 className="w-5 h-5" />
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
