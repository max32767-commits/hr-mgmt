-- 직무 자가진단(8개 분야) 응답 테이블. Supabase 대시보드 > SQL Editor에서 한 번 실행합니다.
-- 이전 버전(7개 직무군)의 job_fit_responses 테이블과는 별개이며, 이전 테이블은 더 쓰지 않습니다.
create table if not exists public.job_career_responses (
  id              bigint generated always as identity primary key,
  created_at      timestamptz not null default now(),
  name            text not null check (char_length(name) between 1 and 40),
  dept            text check (dept is null or char_length(dept) <= 40),
  strength_field  text check (strength_field is null or strength_field in ('SP','RM','PM','FN','HR','OS','DI','AU')),  -- 강점 분야(해본 업무가 없으면 null)
  pref_field      text not null check (pref_field in ('SP','RM','PM','FN','HR','OS','DI','AU')),                       -- 성향 분야
  strength_scores jsonb not null,  -- 분야별 강점 비율(%) {"SP":40,...}
  pref_scores     jsonb not null,  -- 분야별 상황 선택 횟수(0~8)
  experience      jsonb not null,  -- 해본 업무와 자기평가 {"fn2":5,"fn3":4}
  holland         text,            -- 홀랜드 유형 참고값(상위 2개, 예: "CE")
  track           text,            -- 관리 / 전문 / 균형
  answers         jsonb            -- 3단계 18문항에서 고른 값
);
-- 분야 코드: SP 전략기획, RM 연구관리, PM 성과관리, FN 재정관리, HR 인재개발, OS 운영지원, DI 디지털정보, AU 감사

-- 공개 키로는 '추가'만 가능하고, 다른 사람의 응답을 읽거나 고치거나 지울 수 없습니다.
alter table public.job_career_responses enable row level security;
revoke all on public.job_career_responses from anon, authenticated;
grant insert on public.job_career_responses to anon;
create policy "anyone can submit" on public.job_career_responses
  for insert to anon with check (true);

-- 담당자용 조회: 같은 이름으로 여러 번 제출하면 가장 최근 응답만 봅니다.
create or replace view public.job_career_latest with (security_invoker = true) as
select distinct on (name, coalesce(dept,'')) *
from public.job_career_responses
order by name, coalesce(dept,''), created_at desc;
revoke all on public.job_career_latest from anon, authenticated;
