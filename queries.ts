import { createClient } from "@/lib/supabase/client";
import type { Announcement, Lecture } from "@/lib/types";

export async function getAnnouncements(): Promise<Announcement[]> {
  const supabase = createClient();
  if (!supabase) return [];
  const { data, error } = await supabase.from("announcements")
    .select("id,title,body,category,published_at")
    .eq("is_published", true).order("published_at", { ascending: false }).limit(3);
  if (error) { console.error(error.message); return []; }
  return (data ?? []) as Announcement[];
}

export async function getLectures(): Promise<Lecture[]> {
  const supabase = createClient();
  if (!supabase) return [];
  const { data, error } = await supabase.from("lectures")
    .select("id,title,speaker,session,starts_at,venue")
    .eq("is_published", true).gte("starts_at", new Date().toISOString())
    .order("starts_at").limit(3);
  if (error) { console.error(error.message); return []; }
  return (data ?? []) as Lecture[];
}
