export type Announcement = {
  id: string;
  title: string;
  body: string;
  category: string;
  published_at: string;
};
export type Lecture = {
  id: string;
  title: string;
  speaker: string | null;
  session: string;
  starts_at: string;
  venue: string | null;
};
