import React, { useState } from 'react';
import { Filter, Clock, CheckCircle2, Circle, PlayCircle } from 'lucide-react';
import { Card } from '../ui/card';
import { Badge } from '../ui/badge';
import { Button } from '../ui/button';
import { Task, TaskStatus } from '../../types';

interface TaskListScreenProps {
  tasks: Task[];
  onUpdateTaskStatus: (taskId: string, status: TaskStatus) => void;
}

export const TaskListScreen: React.FC<TaskListScreenProps> = ({
  tasks,
  onUpdateTaskStatus,
}) => {
  const [filter, setFilter] = useState<'all' | TaskStatus>('all');

  const getEffortColor = (effort: string) => {
    switch (effort) {
      case 'light':
        return 'bg-emerald-100 text-emerald-700';
      case 'medium':
        return 'bg-amber-100 text-amber-700';
      case 'heavy':
        return 'bg-red-100 text-red-700';
      default:
        return 'bg-gray-100 text-gray-700';
    }
  };

  const getStatusColor = (status: TaskStatus) => {
    switch (status) {
      case 'completed':
        return 'bg-green-100 text-green-700';
      case 'in_progress':
        return 'bg-blue-100 text-blue-700';
      case 'not_started':
        return 'bg-gray-100 text-gray-700';
    }
  };

  const getStatusIcon = (status: TaskStatus) => {
    switch (status) {
      case 'completed':
        return <CheckCircle2 size={20} className="text-green-600" />;
      case 'in_progress':
        return <PlayCircle size={20} className="text-blue-600" />;
      case 'not_started':
        return <Circle size={20} className="text-gray-400" />;
    }
  };

  const formatDeadline = (date: Date) => {
    const now = new Date();
    const diff = date.getTime() - now.getTime();
    const days = Math.ceil(diff / (1000 * 60 * 60 * 24));
    
    if (days === 0) return 'Today';
    if (days === 1) return 'Tomorrow';
    if (days < 0) return `${Math.abs(days)} days overdue`;
    return `${days} days left`;
  };

  const cycleStatus = (currentStatus: TaskStatus): TaskStatus => {
    switch (currentStatus) {
      case 'not_started':
        return 'in_progress';
      case 'in_progress':
        return 'completed';
      case 'completed':
        return 'not_started';
    }
  };

  const filteredTasks = filter === 'all' 
    ? tasks 
    : tasks.filter(task => task.status === filter);

  const sortedTasks = [...filteredTasks].sort((a, b) => {
    // Completed tasks go to bottom
    if (a.status === 'completed' && b.status !== 'completed') return 1;
    if (a.status !== 'completed' && b.status === 'completed') return -1;
    
    // Sort by deadline
    return a.deadline.getTime() - b.deadline.getTime();
  });

  const stats = {
    total: tasks.length,
    notStarted: tasks.filter(t => t.status === 'not_started').length,
    inProgress: tasks.filter(t => t.status === 'in_progress').length,
    completed: tasks.filter(t => t.status === 'completed').length,
  };

  return (
    <div className="pb-20 px-4 pt-6 max-w-screen-lg mx-auto">
      {/* Header */}
      <div className="mb-6">
        <h1 className="mb-1">Task List</h1>
        <p style={{ color: '#717182' }}>Track your progress</p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-4 gap-3 mb-6">
        <Card className="p-3 text-center shadow-sm">
          <div className="text-xl" style={{ fontWeight: 600 }}>
            {stats.total}
          </div>
          <div className="text-xs mt-1" style={{ color: '#717182' }}>
            Total
          </div>
        </Card>
        <Card className="p-3 text-center shadow-sm">
          <div className="text-xl" style={{ fontWeight: 600, color: '#6B7280' }}>
            {stats.notStarted}
          </div>
          <div className="text-xs mt-1" style={{ color: '#717182' }}>
            Not Started
          </div>
        </Card>
        <Card className="p-3 text-center shadow-sm">
          <div className="text-xl" style={{ fontWeight: 600, color: '#3B82F6' }}>
            {stats.inProgress}
          </div>
          <div className="text-xs mt-1" style={{ color: '#717182' }}>
            In Progress
          </div>
        </Card>
        <Card className="p-3 text-center shadow-sm">
          <div className="text-xl" style={{ fontWeight: 600, color: '#10B981' }}>
            {stats.completed}
          </div>
          <div className="text-xs mt-1" style={{ color: '#717182' }}>
            Done
          </div>
        </Card>
      </div>

      {/* Filter */}
      <div className="flex gap-2 mb-6 overflow-x-auto pb-2">
        <Button
          variant={filter === 'all' ? 'default' : 'outline'}
          size="sm"
          onClick={() => setFilter('all')}
          style={filter === 'all' ? { backgroundColor: '#4F46E5' } : {}}
        >
          All
        </Button>
        <Button
          variant={filter === 'not_started' ? 'default' : 'outline'}
          size="sm"
          onClick={() => setFilter('not_started')}
          style={filter === 'not_started' ? { backgroundColor: '#6B7280' } : {}}
        >
          Not Started
        </Button>
        <Button
          variant={filter === 'in_progress' ? 'default' : 'outline'}
          size="sm"
          onClick={() => setFilter('in_progress')}
          style={filter === 'in_progress' ? { backgroundColor: '#3B82F6' } : {}}
        >
          In Progress
        </Button>
        <Button
          variant={filter === 'completed' ? 'default' : 'outline'}
          size="sm"
          onClick={() => setFilter('completed')}
          style={filter === 'completed' ? { backgroundColor: '#10B981' } : {}}
        >
          Completed
        </Button>
      </div>

      {/* Task List */}
      <div className="space-y-3">
        {sortedTasks.map((task) => (
          <Card
            key={task.id}
            className="p-4 shadow-sm transition-all"
            style={{
              opacity: task.status === 'completed' ? 0.6 : 1,
              borderLeft: task.status === 'in_progress' ? '4px solid #4F46E5' : undefined,
            }}
          >
            <div className="flex items-start gap-3">
              {/* Status Toggle */}
              <button
                onClick={() => onUpdateTaskStatus(task.id, cycleStatus(task.status))}
                className="mt-1 flex-shrink-0 transition-transform hover:scale-110"
              >
                {getStatusIcon(task.status)}
              </button>

              {/* Task Content */}
              <div className="flex-1 min-w-0">
                <div className="flex items-start justify-between gap-3 mb-2">
                  <h4
                    className={task.status === 'completed' ? 'line-through' : ''}
                    style={{ color: task.status === 'completed' ? '#9CA3AF' : undefined }}
                  >
                    {task.title}
                  </h4>
                  <Badge
                    variant="outline"
                    className={getEffortColor(task.effort)}
                  >
                    {task.effort}
                  </Badge>
                </div>

                <p className="text-sm mb-3" style={{ color: '#717182' }}>
                  {task.subject}
                </p>

                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2 text-xs" style={{ color: '#9CA3AF' }}>
                    <Clock size={14} />
                    <span>{formatDeadline(task.deadline)}</span>
                  </div>
                  <Badge
                    variant="outline"
                    className={getStatusColor(task.status)}
                  >
                    {task.status.replace('_', ' ')}
                  </Badge>
                </div>
              </div>
            </div>
          </Card>
        ))}
      </div>

      {sortedTasks.length === 0 && (
        <div className="text-center py-12">
          <div className="text-6xl mb-4">📝</div>
          <p style={{ color: '#717182' }}>
            {filter === 'all' ? 'No tasks yet' : `No ${filter.replace('_', ' ')} tasks`}
          </p>
        </div>
      )}
    </div>
  );
};
