import { useState } from 'react';
import { ArrowRight } from 'lucide-react';

interface OnboardingProps {
  onComplete: (stream: string, careerGoal: string) => void;
}

const streams = [
  'Computer Science',
  'Information Technology',
  'Software Engineering',
  'Cybersecurity',
  'Data Science',
  'Web Development',
];

const careerGoals = [
  'Software Developer',
  'Penetration Tester',
  'Data Analyst',
  'Full Stack Developer',
  'DevOps Engineer',
  'Machine Learning Engineer',
  'Cybersecurity Analyst',
  'Mobile App Developer',
];

export function Onboarding({ onComplete }: OnboardingProps) {
  const [step, setStep] = useState(1);
  const [selectedStream, setSelectedStream] = useState('');
  const [selectedCareer, setSelectedCareer] = useState('');

  const handleNext = () => {
    if (step === 1 && selectedStream) {
      setStep(2);
    } else if (step === 2 && selectedCareer) {
      onComplete(selectedStream, selectedCareer);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-indigo-50 via-blue-50 to-slate-50 flex items-center justify-center p-4">
      <div className="w-full max-w-2xl">
        {/* Header */}
        <div className="text-center mb-12">
          <h1 className="text-4xl mb-3 text-slate-800">
            Welcome to LoadLens
          </h1>
          <p className="text-slate-600">
            Your calm companion for managing academic workload
          </p>
        </div>

        {/* Progress */}
        <div className="flex items-center justify-center gap-2 mb-8">
          <div className={`h-2 w-24 rounded-full transition-colors ${
            step >= 1 ? 'bg-indigo-500' : 'bg-slate-200'
          }`} />
          <div className={`h-2 w-24 rounded-full transition-colors ${
            step >= 2 ? 'bg-indigo-500' : 'bg-slate-200'
          }`} />
        </div>

        {/* Content Card */}
        <div className="bg-white rounded-2xl shadow-lg p-8 mb-6">
          {step === 1 ? (
            <>
              <h2 className="text-2xl mb-2 text-slate-800">
                What's your stream?
              </h2>
              <p className="text-slate-500 mb-6">
                Select your area of study
              </p>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {streams.map((stream) => (
                  <button
                    key={stream}
                    onClick={() => setSelectedStream(stream)}
                    className={`p-4 rounded-xl border-2 transition-all text-left ${
                      selectedStream === stream
                        ? 'border-indigo-500 bg-indigo-50 text-indigo-700'
                        : 'border-slate-200 hover:border-slate-300 text-slate-700'
                    }`}
                  >
                    {stream}
                  </button>
                ))}
              </div>
            </>
          ) : (
            <>
              <h2 className="text-2xl mb-2 text-slate-800">
                What's your career goal?
              </h2>
              <p className="text-slate-500 mb-6">
                Where do you see yourself heading?
              </p>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 max-h-96 overflow-y-auto">
                {careerGoals.map((career) => (
                  <button
                    key={career}
                    onClick={() => setSelectedCareer(career)}
                    className={`p-4 rounded-xl border-2 transition-all text-left ${
                      selectedCareer === career
                        ? 'border-indigo-500 bg-indigo-50 text-indigo-700'
                        : 'border-slate-200 hover:border-slate-300 text-slate-700'
                    }`}
                  >
                    {career}
                  </button>
                ))}
              </div>
            </>
          )}
        </div>

        {/* Action Button */}
        <button
          onClick={handleNext}
          disabled={step === 1 ? !selectedStream : !selectedCareer}
          className="w-full bg-indigo-600 text-white py-4 rounded-xl hover:bg-indigo-700 disabled:bg-slate-300 disabled:cursor-not-allowed transition-colors flex items-center justify-center gap-2"
        >
          {step === 1 ? 'Continue' : 'Get Started'}
          <ArrowRight className="w-5 h-5" />
        </button>

        {step === 2 && (
          <button
            onClick={() => setStep(1)}
            className="w-full text-slate-600 py-3 mt-3 hover:text-slate-800 transition-colors"
          >
            Back
          </button>
        )}
      </div>
    </div>
  );
}
