import { Flame, Trophy } from 'lucide-react';

interface StreakCounterProps {
  streak: number;
  points: number;
}

export function StreakCounter({ streak, points }: StreakCounterProps) {
  return (
    <div className="flex gap-3">
      {/* Streak */}
      <div className="flex items-center gap-1.5 bg-orange-50 px-3 py-2 rounded-full">
        <Flame className="w-4 h-4 text-orange-500" />
        <span className="text-sm text-orange-700">{streak}</span>
      </div>

      {/* Points */}
      <div className="flex items-center gap-1.5 bg-indigo-50 px-3 py-2 rounded-full">
        <Trophy className="w-4 h-4 text-indigo-500" />
        <span className="text-sm text-indigo-700">{points}</span>
      </div>
    </div>
  );
}
