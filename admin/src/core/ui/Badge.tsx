export type Tone = 'success' | 'waiting' | 'danger' | 'neutral';

export interface Status {
  text: string;
  tone: Tone;
}

export function Badge({ text, tone }: Status) {
  return <span className={`badge ${tone}`}>{text}</span>;
}
