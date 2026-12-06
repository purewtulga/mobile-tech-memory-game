/// Тоглоомын картын сэдэв (Theme) загвар.
class GameTheme {
  const GameTheme({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.symbols,
  });

  final String id;
  final String name;
  final String icon;
  final String description;
  final List<String> symbols;

  /// Мобайл ба Технологийн сэдэв (Төслийн үндсэн сэдэв)
  static const mobileTech = GameTheme(
    id: 'tech',
    name: 'Mobile Tech',
    icon: '💻',
    description: 'Flutter, Android, Gadgets & Code',
    symbols: [
      '📱', // Утас
      '💻', // Зөөврийн компьютер
      '🤖', // Android / Робот
      '⚡', // Dart / Хурд
      '🚀', // Release / Гаралт
      '🐛', // Debug / Bug
      '💾', // Санах ой / Database
      '🌐', // Вэб / Cloud
      '📡', // Сүлжээ / API
      '🎮', // Game Dev
      '💡', // Оюун ухаан / AI
      '🔥', // Firebase
    ],
  );

  /// Амьтдын сэдэв
  static const animals = GameTheme(
    id: 'animals',
    name: 'Амьтад',
    icon: '🐶',
    description: 'Хөөрхөн амьтдын дүрстэй',
    symbols: [
      '🐶', '🐱', '🐭', '🐹', '🐰', '🦊',
      '🐻', '🐼', '🐨', '🐯', '🦁', '🐸',
    ],
  );

  /// Хоол ба Амттан
  static const food = GameTheme(
    id: 'food',
    name: 'Хоол & Жимс',
    icon: '🍕',
    description: 'Амттай хоол, амттан, жимс',
    symbols: [
      '🍕', '🍔', '🍟', '🍩', '🍦', '🍓',
      '🥑', '🍉', '🍿', '🍣', '🥞', '🥐',
    ],
  );

  /// Спорт & Тоглоом
  static const gaming = GameTheme(
    id: 'gaming',
    name: 'Тоглоом & Спорт',
    icon: '🎮',
    description: 'Спорт, видео тоглоомын дүрсүүд',
    symbols: [
      '⚽', '🏀', '🎾', '🎳', '🎯', '🎲',
      '🧩', '🏆', '🥇', '👾', '🕹️', '🎸',
    ],
  );

  static const List<GameTheme> allThemes = [
    mobileTech,
    animals,
    food,
    gaming,
  ];
}
