import React from 'react';
import { useQuery } from '@tanstack/react-query';

interface NudgeBannerProps {
  studentId: string;
}

interface NudgeResponse {
  should_show: boolean;
  message?: string;
  days_since_first_session?: number;
  sessions_count?: number;
}

export default function NudgeBanner({ studentId }: NudgeBannerProps) {
  const { data: nudgeData } = useQuery<NudgeResponse>({
    queryKey: ['nudge', studentId],
    queryFn: async () => {
      const response = await fetch('/api/companion/nudge');
      if (!response.ok) throw new Error('Failed to fetch nudge status');
      return response.json();
    },
    refetchInterval: 300000, // Refetch every 5 minutes
  });

  if (!nudgeData?.should_show) return null;

  return (
    <div className="bg-gradient-to-r from-yellow-50 to-orange-50 border-b border-yellow-300 p-4">
      <div className="flex items-start gap-3">
        <span className="text-xl">💡</span>
        <div className="flex-1">
          <p className="text-sm font-semibold text-yellow-900 mb-1">
            Keep your momentum going!
          </p>
          <p className="text-xs text-yellow-800 mb-2">
            {nudgeData.message || "You've had fewer than 3 sessions in your first week. Book your next session to maintain your progress!"}
          </p>
          {nudgeData.sessions_count !== undefined && (
            <p className="text-xs text-yellow-700">
              Sessions completed: {nudgeData.sessions_count}/3
            </p>
          )}
        </div>
      </div>
      <button className="mt-2 w-full text-xs bg-yellow-500 text-white px-4 py-2 rounded hover:bg-yellow-600 transition-colors">
        Book Next Session
      </button>
    </div>
  );
}

