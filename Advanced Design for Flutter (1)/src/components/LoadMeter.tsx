import React from 'react';
import { LoadLevel } from '../types';

interface LoadMeterProps {
  level: LoadLevel;
  percentage: number;
}

export const LoadMeter: React.FC<LoadMeterProps> = ({ level, percentage }) => {
  const getColor = () => {
    switch (level) {
      case 'safe':
        return '#10B981';
      case 'heavy':
        return '#F59E0B';
      case 'overload':
        return '#EF4444';
    }
  };

  const getLabel = () => {
    switch (level) {
      case 'safe':
        return 'Safe';
      case 'heavy':
        return 'Heavy';
      case 'overload':
        return 'Overload';
    }
  };

  const circumference = 2 * Math.PI * 70;
  const strokeDashoffset = circumference - (percentage / 100) * circumference;

  return (
    <div className="flex flex-col items-center justify-center">
      <div className="relative w-48 h-48">
        <svg className="transform -rotate-90 w-48 h-48">
          {/* Background circle */}
          <circle
            cx="96"
            cy="96"
            r="70"
            stroke="#e5e7eb"
            strokeWidth="12"
            fill="none"
          />
          {/* Progress circle */}
          <circle
            cx="96"
            cy="96"
            r="70"
            stroke={getColor()}
            strokeWidth="12"
            fill="none"
            strokeDasharray={circumference}
            strokeDashoffset={strokeDashoffset}
            strokeLinecap="round"
            className="transition-all duration-1000 ease-out"
          />
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <span className="text-4xl" style={{ fontWeight: 600 }}>
            {percentage}%
          </span>
          <span className="text-sm mt-1" style={{ color: '#717182' }}>
            {getLabel()}
          </span>
        </div>
      </div>
    </div>
  );
};
