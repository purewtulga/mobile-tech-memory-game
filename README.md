# Mobile Tech Memory

Flutter + Provider дээр бүтсэн санах ойн карт тоглоом. Карт эргүүлж хос олно.

- Figma загвар: https://www.figma.com/design/6fSArYKdWqCpE3OwKGGLXC
- [MemoryGame_PPT https://1drv.ms/p/c/f59d68a676531cf0/IQB-mmn5hCIsSK5ofBRz0TdEAbAXI1WqUF_NasMvFZz43gI?e=SkRhTF

## Боломжууд

- 3 түвшин: Хялбар (4x3), Дунд (4x4), Хэцүү (6x4)
- 4 сэдэв: Mobile Tech, Амьтад, Хоол & Жимс, Тоглоом & Спорт
- Pause, Hint (нэг тоглолтод 3 удаа, бүр -50 оноо), 1-3 одны үнэлгээ
- Тэргүүлэгчдийн жагсаалт, төхөөрөмж дээр хадгалагдана (`shared_preferences`)

## Оноо бодох

`хосын тоо * 300 - алхам * 10 - секунд * 3 - hint * 50` (доод хязгаар 100).

## Ажиллуулах

```
flutter pub get
flutter test
flutter run
```

## Бүтэц

```
lib/
  models/     GameLevel, GameTheme, MemoryCard, ScoreEntry
  logic/      GameProvider (тоглоомын төлөв, оноо)
  services/   ScoreService (InMemory, Local; Firebase: docs/firebase)
  screens/    Home, Level, Game, Result, Leaderboard
  widgets/    CardWidget, PlayerNameDialog, AppBackground
```

Дэлгэрэнгүй: [docs/CODE_GUIDE.md](docs/CODE_GUIDE.md)
