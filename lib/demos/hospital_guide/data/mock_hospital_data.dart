import 'package:flutter/material.dart';

import 'package:animations_mockup/demos/hospital_guide/models/hospital_article.dart';

const hospitalCategories = <HospitalCategory>[
  HospitalCategory(
    id: 'first-day',
    title: 'First day basics',
    description: 'The short route from reception to your first ward briefing.',
    icon: Icons.badge_rounded,
    color: Color(0xFF1B7F7A),
  ),
  HospitalCategory(
    id: 'people',
    title: 'Who to talk to',
    description:
        'Know the names, roles, and handoff points that keep a shift moving.',
    icon: Icons.groups_rounded,
    color: Color(0xFF356AC3),
  ),
  HospitalCategory(
    id: 'garb',
    title: 'Garb and lockers',
    description:
        'Find scrubs, changing rooms, badges, and clean storage without wandering.',
    icon: Icons.checkroom_rounded,
    color: Color(0xFF6F7B2F),
  ),
  HospitalCategory(
    id: 'tools',
    title: 'Tools and rooms',
    description:
        'A compact map of carts, supplies, medication rooms, and basic equipment.',
    icon: Icons.medical_services_rounded,
    color: Color(0xFFB65D3A),
  ),
  HospitalCategory(
    id: 'rhythm',
    title: 'Shift rhythm',
    description:
        'How rounds, notes, breaks, and end-of-day sign-out usually fit together.',
    icon: Icons.schedule_rounded,
    color: Color(0xFF7657A6),
  ),
];

const hospitalArticles = <HospitalArticle>[
  HospitalArticle(
    id: 'arrival-checklist',
    title: 'Arrival checklist',
    summary:
        'A calm first-hour checklist for getting through reception, badge pickup, locker access, and your first team huddle.',
    categoryId: 'first-day',
    level: SkillLevel.beginner,
    readMinutes: 3,
    tags: ['first day', 'badge', 'orientation', 'reception'],
    sections: [
      ArticleSection(
        heading: 'Start at the education desk',
        body:
            'Arrive a little early and check in at the education or medical staffing desk. They usually confirm your placement, hand you your temporary badge, and point you toward the changing area or ward coordinator.',
      ),
      ArticleSection(
        heading: 'Ask for the ward contact',
        body:
            'Before heading upstairs, ask who is expecting you on the ward. A named nurse-in-charge, resident, or clinical educator is much easier to find than asking broadly for the team.',
      ),
      ArticleSection(
        heading: 'Keep the first hour simple',
        body:
            'Your goal is not to know everything immediately. Get your badge working, find the lockers, introduce yourself to the coordinator, and learn where the team gathers before rounds.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'ward-orientation',
    title: 'Reading the ward layout',
    summary:
        'A quick guide to the spaces you will use most: nurses station, clean utility, dirty utility, medication room, staff room, and emergency trolley.',
    categoryId: 'first-day',
    level: SkillLevel.beginner,
    readMinutes: 4,
    tags: ['ward', 'layout', 'orientation', 'map'],
    sections: [
      ArticleSection(
        heading: 'Find the nurses station first',
        body:
            'The nurses station is the practical center of the ward. Patient boards, phone numbers, handover notes, and quick questions usually start there.',
      ),
      ArticleSection(
        heading: 'Learn clean versus dirty flow',
        body:
            'Clean utility rooms hold unopened supplies. Dirty utility rooms are for used items and disposal. Keeping those separate is one of the simplest ways to avoid infection-control mistakes.',
      ),
      ArticleSection(
        heading: 'Notice emergency landmarks',
        body:
            'Ask where the emergency trolley, oxygen points, suction, and nearest call buttons are. You may never need them on day one, but knowing where they are lowers stress if someone else does.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'key-people',
    title: 'Who helps with what',
    summary:
        'The practical people map: nurse-in-charge, senior resident, attending, unit clerk, pharmacist, and clinical educator.',
    categoryId: 'people',
    level: SkillLevel.beginner,
    readMinutes: 3,
    tags: ['team', 'roles', 'contacts', 'handoff'],
    sections: [
      ArticleSection(
        heading: 'Nurse-in-charge',
        body:
            'The nurse-in-charge usually knows the ward flow best: bed changes, urgent issues, family questions, and which patient needs attention first.',
      ),
      ArticleSection(
        heading: 'Senior resident or registrar',
        body:
            'This is often your first clinical escalation point. Ask them how they prefer updates: in person, by phone, or grouped after rounds unless urgent.',
      ),
      ArticleSection(
        heading: 'Unit clerk and pharmacist',
        body:
            'The unit clerk can solve practical access and paperwork questions. The pharmacist is the right person for medication availability, interactions, and local prescribing habits.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'asking-good-questions',
    title: 'Asking useful questions',
    summary:
        'How to ask for help in a way that is quick, clear, and respectful of a busy clinical team.',
    categoryId: 'people',
    level: SkillLevel.beginner,
    readMinutes: 3,
    tags: ['communication', 'questions', 'teamwork'],
    sections: [
      ArticleSection(
        heading: 'Lead with context',
        body:
            'Start with the patient, the problem, and what you need. For example: "I am with bed 12, their pain score changed, and I want to check the next step."',
      ),
      ArticleSection(
        heading: 'Batch non-urgent items',
        body:
            'If something can wait, keep a small list and ask during a natural pause. Urgent safety concerns should always interrupt politely and directly.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'scrubs-and-badge',
    title: 'Scrubs, badge, and lockers',
    summary:
        'Where to get clean scrubs, how to handle locker access, and what to keep on your badge reel.',
    categoryId: 'garb',
    level: SkillLevel.beginner,
    readMinutes: 3,
    tags: ['scrubs', 'locker', 'badge', 'changing room'],
    sections: [
      ArticleSection(
        heading: 'Scrub access',
        body:
            'Most hospitals issue scrubs from a linen room, vending unit, or changing area shelf. If stock is low, ask the ward coordinator before borrowing from a specialty area.',
      ),
      ArticleSection(
        heading: 'Badge basics',
        body:
            'Keep your ID visible and check whether it opens medication rooms, staff doors, and charting stations. Report access problems early; they are much easier to fix before a busy afternoon.',
      ),
      ArticleSection(
        heading: 'What to carry',
        body:
            'A pen, small notebook, phone policy card, and hospital map are enough for the first shift. Avoid loading your pockets before you know what the team actually uses.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'supply-locations',
    title: 'Finding common tools',
    summary:
        'A quick tour of gloves, dressings, sample bags, observation equipment, computer stations, and chargers.',
    categoryId: 'tools',
    level: SkillLevel.beginner,
    readMinutes: 4,
    tags: ['supplies', 'equipment', 'tools', 'rooms'],
    sections: [
      ArticleSection(
        heading: 'Observation equipment',
        body:
            'Blood pressure cuffs, thermometers, pulse oximeters, and weighing scales are often shared across bays. Return them to the same charging or docking point so the next person can find them.',
      ),
      ArticleSection(
        heading: 'Clean supplies',
        body:
            'Gloves, masks, dressings, syringes, and sample bags are usually in clean utility cupboards. Check local labeling before opening drawers; many wards organize supplies by procedure.',
      ),
      ArticleSection(
        heading: 'Computers and labels',
        body:
            'Ask which computers are for charting, which are for orders, and where patient labels print. This saves a surprising amount of time during admissions or discharges.',
      ),
    ],
  ),
  HospitalArticle(
    id: 'daily-flow',
    title: 'A normal day on the ward',
    summary:
        'The basic rhythm: pre-rounding, team round, jobs list, patient updates, notes, breaks, and sign-out.',
    categoryId: 'rhythm',
    level: SkillLevel.beginner,
    readMinutes: 4,
    tags: ['shift', 'rounds', 'notes', 'sign-out'],
    sections: [
      ArticleSection(
        heading: 'Morning setup',
        body:
            'Check where the team meets, whether you should pre-read notes, and how the patient list is shared. Keep your own task list short and visible.',
      ),
      ArticleSection(
        heading: 'After rounds',
        body:
            'Jobs usually split into urgent clinical tasks, calls, documentation, and follow-up results. Clarify what you are allowed to do independently and what needs review.',
      ),
      ArticleSection(
        heading: 'End-of-day sign-out',
        body:
            'Before leaving, make sure outstanding jobs are either finished or handed over with patient name, issue, current state, and the next action needed.',
      ),
    ],
  ),
];
