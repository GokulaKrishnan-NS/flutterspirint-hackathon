import { useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { Task } from '../App';

interface CalendarViewProps {
  tasks: Task[];
}

export function CalendarView({ tasks }: CalendarViewProps) {
  const [currentDate, setCurrentDate] = useState(new Date());
  const [selectedDay, setSelectedDay] = useState<string | null>(null);

  // Get days in month
  const year = currentDate.getFullYear();
  const month = currentDate.getMonth();
  const firstDay = new Date(year, month, 1);
  const lastDay = new Date(year, month + 1, 0);
  const daysInMonth = lastDay.getDate();
  const startingDayOfWeek = firstDay.getDay();

  const monthNames = ['January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'];

  // Calculate load for each day
  const getDayLoad = (day: number) => {
    const dateStr = new Date(year, month, day).toISOString().split('T')[0];
    const dayTasks = tasks.filter(task => {
      const taskDate = task.deadline.split('T')[0];
      return taskDate === dateStr && task.status !== 'completed';
    });

    const weights = { light: 1, medium: 2, heavy: 3 };
    return dayTasks.reduce((sum, task) => sum + weights[task.effort], 0);
  };

  // Get color based on load
  const getLoadColor = (load: number) => {
    if (load === 0) return 'bg-slate-100 text-slate-400';
    if (load <= 2) return 'bg-green-200 text-green-800';
    if (load <= 4) return 'bg-yellow-200 text-yellow-800';
    if (load <= 6) return 'bg-orange-300 text-orange-900';
    return 'bg-red-400 text-red-900';
  };

  // Navigate months
  const prevMonth = () => {
    setCurrentDate(new Date(year, month - 1, 1));
    setSelectedDay(null);
  };

  const nextMonth = () => {
    setCurrentDate(new Date(year, month + 1, 1));
    setSelectedDay(null);
  };

  // Get tasks for selected day
  const getSelectedDayTasks = () => {
    if (!selectedDay) return [];
    const dayTasks = tasks.filter(task => {
      const taskDate = task.deadline.split('T')[0];
      return taskDate === selectedDay;
    });
    return dayTasks;
  };

  const selectedDayTasks = getSelectedDayTasks();

  // Format date for display (avoid timezone issues)
  const formatSelectedDate = (dateStr: string) => {
    const [year, month, day] = dateStr.split('-').map(Number);
    const date = new Date(year, month - 1, day);
    return date.toLocaleDateString('en-US', { 
      weekday: 'long', 
      month: 'long', 
      day: 'numeric' 
    });
  };

  return (
    <div className="p-4 pt-6">
      <div className="mb-6">
        <h1 className="text-3xl mb-1 text-slate-800">
          Mental Load View
        </h1>
        <p className="text-slate-500">
          Visualize stress, not dates
        </p>
      </div>

      <div className="bg-white rounded-2xl shadow-lg p-6 mb-4">
        {/* Month Navigation */}
        <div className="flex items-center justify-between mb-6">
          <button
            onClick={prevMonth}
            className="p-2 hover:bg-slate-100 rounded-lg transition-colors"
          >
            <ChevronLeft className="w-5 h-5 text-slate-600" />
          </button>
          <h2 className="text-xl text-slate-800">
            {monthNames[month]} {year}
          </h2>
          <button
            onClick={nextMonth}
            className="p-2 hover:bg-slate-100 rounded-lg transition-colors"
          >
            <ChevronRight className="w-5 h-5 text-slate-600" />
          </button>
        </div>

        {/* Calendar Grid */}
        <div className="grid grid-cols-7 gap-2 mb-4">
          {/* Day headers */}
          {['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map(day => (
            <div key={day} className="text-center text-xs text-slate-500 pb-2">
              {day}
            </div>
          ))}

          {/* Empty cells for days before month starts */}
          {Array.from({ length: startingDayOfWeek }).map((_, i) => (
            <div key={`empty-${i}`} />
          ))}

          {/* Days */}
          {Array.from({ length: daysInMonth }).map((_, i) => {
            const day = i + 1;
            const load = getDayLoad(day);
            const dateStr = new Date(year, month, day).toISOString().split('T')[0];
            const today = new Date();
            const todayStr = new Date(today.getFullYear(), today.getMonth(), today.getDate()).toISOString().split('T')[0];
            const isToday = dateStr === todayStr;
            const isSelected = selectedDay === dateStr;

            return (
              <button
                key={day}
                onClick={() => setSelectedDay(isSelected ? null : dateStr)}
                className={`aspect-square rounded-lg flex flex-col items-center justify-center transition-all ${
                  getLoadColor(load)
                } ${isToday ? 'ring-2 ring-indigo-500' : ''} ${
                  isSelected ? 'ring-2 ring-slate-700' : ''
                } hover:scale-105`}
              >
                <span className="text-sm">{day}</span>
                {load > 0 && (
                  <span className="text-xs opacity-70">{load}</span>
                )}
              </button>
            );
          })}
        </div>

        {/* Legend */}
        <div className="flex items-center justify-center gap-4 pt-4 border-t border-slate-200">
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-green-200 rounded" />
            <span className="text-xs text-slate-600">Light</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-yellow-200 rounded" />
            <span className="text-xs text-slate-600">Medium</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-orange-300 rounded" />
            <span className="text-xs text-slate-600">Heavy</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-red-400 rounded" />
            <span className="text-xs text-slate-600">Overload</span>
          </div>
        </div>
      </div>

      {/* Selected Day Tasks */}
      {selectedDay && (
        <div className="bg-white rounded-2xl shadow-lg p-6">
          <h3 className="text-lg mb-4 text-slate-800">
            {formatSelectedDate(selectedDay)}
          </h3>

          {selectedDayTasks.length === 0 ? (
            <p className="text-slate-500 text-center py-4">
              No tasks for this day
            </p>
          ) : (
            <div className="space-y-3">
              {selectedDayTasks.map(task => {
                const effortColor = {
                  light: 'bg-green-100 text-green-700',
                  medium: 'bg-yellow-100 text-yellow-700',
                  heavy: 'bg-red-100 text-red-700',
                };

                const statusColor = {
                  'not-started': 'text-slate-500',
                  'in-progress': 'text-indigo-600',
                  'completed': 'text-green-600 line-through opacity-60',
                };

                return (
                  <div key={task.id} className="p-3 bg-slate-50 rounded-lg">
                    <div className={`mb-1 ${statusColor[task.status]}`}>
                      {task.name}
                    </div>
                    <div className="flex items-center gap-2">
                      <span className="text-sm text-slate-500">{task.subject}</span>
                      <span className={`px-2 py-0.5 rounded-full text-xs ${effortColor[task.effort]}`}>
                        {task.effort}
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      )}
    </div>
  );
}