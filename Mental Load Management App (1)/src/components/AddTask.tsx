import { useState } from 'react';
import { X } from 'lucide-react';
import { Task } from '../App';

interface AddTaskProps {
  onAdd: (task: Omit<Task, 'id' | 'createdAt'>) => void;
  onCancel: () => void;
}

export function AddTask({ onAdd, onCancel }: AddTaskProps) {
  const [name, setName] = useState('');
  const [subject, setSubject] = useState('');
  const [deadline, setDeadline] = useState('');
  const [effort, setEffort] = useState<'light' | 'medium' | 'heavy'>('medium');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (name && subject && deadline) {
      onAdd({
        name,
        subject,
        deadline,
        effort,
        status: 'not-started',
      });
    }
  };

  const today = new Date().toISOString().split('T')[0];

  return (
    <div className="p-4 pt-6">
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="text-3xl mb-1 text-slate-800">
            Add New Task
          </h1>
          <p className="text-slate-500">
            10-second rule: Keep it simple
          </p>
        </div>
        <button
          onClick={onCancel}
          className="p-2 hover:bg-slate-100 rounded-lg transition-colors"
        >
          <X className="w-6 h-6 text-slate-600" />
        </button>
      </div>

      <form onSubmit={handleSubmit} className="bg-white rounded-2xl shadow-lg p-6">
        {/* Task Name */}
        <div className="mb-6">
          <label className="block text-slate-700 mb-2">
            Task Name
          </label>
          <input
            type="text"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g., Complete Lab Assignment 3"
            className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
            required
          />
        </div>

        {/* Subject */}
        <div className="mb-6">
          <label className="block text-slate-700 mb-2">
            Subject
          </label>
          <input
            type="text"
            value={subject}
            onChange={(e) => setSubject(e.target.value)}
            placeholder="e.g., Data Structures"
            className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
            required
          />
        </div>

        {/* Deadline */}
        <div className="mb-6">
          <label className="block text-slate-700 mb-2">
            Deadline
          </label>
          <input
            type="date"
            value={deadline}
            onChange={(e) => setDeadline(e.target.value)}
            min={today}
            className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
            required
          />
        </div>

        {/* Effort Selector */}
        <div className="mb-8">
          <label className="block text-slate-700 mb-3">
            Effort Level
          </label>
          <div className="grid grid-cols-3 gap-3">
            <button
              type="button"
              onClick={() => setEffort('light')}
              className={`p-4 rounded-xl border-2 transition-all ${
                effort === 'light'
                  ? 'border-green-500 bg-green-50'
                  : 'border-slate-200 hover:border-slate-300'
              }`}
            >
              <div className="flex items-center justify-center mb-2">
                <div className={`w-8 h-8 rounded-full ${
                  effort === 'light' ? 'bg-green-500' : 'bg-slate-300'
                }`} />
              </div>
              <div className={`text-sm text-center ${
                effort === 'light' ? 'text-green-700' : 'text-slate-600'
              }`}>
                Light
              </div>
            </button>

            <button
              type="button"
              onClick={() => setEffort('medium')}
              className={`p-4 rounded-xl border-2 transition-all ${
                effort === 'medium'
                  ? 'border-yellow-500 bg-yellow-50'
                  : 'border-slate-200 hover:border-slate-300'
              }`}
            >
              <div className="flex items-center justify-center mb-2">
                <div className={`w-8 h-8 rounded-full ${
                  effort === 'medium' ? 'bg-yellow-500' : 'bg-slate-300'
                }`} />
              </div>
              <div className={`text-sm text-center ${
                effort === 'medium' ? 'text-yellow-700' : 'text-slate-600'
              }`}>
                Medium
              </div>
            </button>

            <button
              type="button"
              onClick={() => setEffort('heavy')}
              className={`p-4 rounded-xl border-2 transition-all ${
                effort === 'heavy'
                  ? 'border-red-500 bg-red-50'
                  : 'border-slate-200 hover:border-slate-300'
              }`}
            >
              <div className="flex items-center justify-center mb-2">
                <div className={`w-8 h-8 rounded-full ${
                  effort === 'heavy' ? 'bg-red-500' : 'bg-slate-300'
                }`} />
              </div>
              <div className={`text-sm text-center ${
                effort === 'heavy' ? 'text-red-700' : 'text-slate-600'
              }`}>
                Heavy
              </div>
            </button>
          </div>
        </div>

        {/* Submit Button */}
        <button
          type="submit"
          className="w-full bg-indigo-600 text-white py-3 rounded-xl hover:bg-indigo-700 transition-colors"
        >
          Add Task
        </button>
      </form>
    </div>
  );
}
