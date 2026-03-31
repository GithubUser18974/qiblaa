class IslamicEvent {
  final int month;
  final int day;
  final String name;
  final String description;

  const IslamicEvent({
    required this.month, 
    required this.day, 
    required this.name,
    this.description = '',
  });
}

const List<IslamicEvent> kIslamicEvents = [
  IslamicEvent(month: 1, day: 1, name: 'Islamic New Year', description: 'The first day of the new Hijri year.'),
  IslamicEvent(month: 1, day: 10, name: 'Day of Ashura', description: 'A day of fasting and historical remembrance.'),
  IslamicEvent(month: 3, day: 12, name: 'Mawlid al-Nabi', description: 'Birth of Prophet Muhammad (PBUH).'),
  IslamicEvent(month: 7, day: 27, name: 'Isra and Mi\'raj', description: 'The miraculous night journey of the Prophet.'),
  IslamicEvent(month: 8, day: 15, name: 'Mid-Sha\'ban', description: 'A night of worship and forgiveness.'),
  IslamicEvent(month: 9, day: 1, name: 'Ramadan Begins', description: 'The start of the holy month of fasting.'),
  IslamicEvent(month: 9, day: 27, name: 'Laylat al-Qadr', description: 'The Night of Decree (Expected).'),
  IslamicEvent(month: 10, day: 1, name: 'Eid al-Fitr', description: 'The festival of breaking the fast.'),
  IslamicEvent(month: 12, day: 9, name: 'Day of Arafah', description: 'The climax of the Hajj pilgrimage.'),
  IslamicEvent(month: 12, day: 10, name: 'Eid al-Adha', description: 'The festival of sacrifice.'),
];
