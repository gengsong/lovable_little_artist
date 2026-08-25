



enum ChallengeGuideKind {
  balloonRescue,
  dinosaurEgg,
  magicTail,
  threeCircles,
  penguinRide,
  cloudFriend,
  halfButterfly,
  funnyMonster,
  oceanWindow,
  moonHome,
  robotFriend,
  secretTree,
  spacePet,
  rainyDay,
}

class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.title,
    required this.story,
    required this.prompt,
    required this.hint,
    required this.emoji,
    required this.guide,
  });

  final String id;
  final String title;
  final String story;
  final String prompt;
  final String hint;
  final String emoji;
  final ChallengeGuideKind guide;
}

const dailyChallenges = <DailyChallenge>[
  DailyChallenge(
    id: 'balloon-rescue',
    title: '气球救援队',
    story: '小兔子的气球飞到了高高的天空。',
    prompt: '画一个神奇工具，帮小兔子把气球拿回来！',
    hint: '它可以很长、会飞，或者拥有魔法。',
    emoji: '🎈',
    guide: ChallengeGuideKind.balloonRescue,
  ),
  DailyChallenge(
    id: 'dinosaur-egg',
    title: '恐龙蛋的秘密',
    story: '咔嚓！一颗恐龙蛋裂开了一条缝。',
    prompt: '猜猜里面是谁，把它画出来吧！',
    hint: '也许是恐龙宝宝，也许是从没见过的新朋友。',
    emoji: '🥚',
    guide: ChallengeGuideKind.dinosaurEgg,
  ),
  DailyChallenge(
    id: 'magic-tail',
    title: '神奇尾巴设计师',
    story: '小动物醒来，发现自己的尾巴不见了。',
    prompt: '给它设计一条独一无二的神奇尾巴！',
    hint: '尾巴可以像彩虹、火箭或者一朵花。',
    emoji: '🦊',
    guide: ChallengeGuideKind.magicTail,
  ),
  DailyChallenge(
    id: 'three-circles',
    title: '三个圆变变变',
    story: '画纸上滚来了三个圆，它们想变成不同的东西。',
    prompt: '把三个圆分别变成三个有趣的新朋友！',
    hint: '加几笔，它们可以变成脸、星球或者食物。',
    emoji: '⭕',
    guide: ChallengeGuideKind.threeCircles,
  ),
  DailyChallenge(
    id: 'penguin-ride',
    title: '企鹅旅行车',
    story: '小企鹅要去很远的地方参加冰雪派对。',
    prompt: '为它设计一辆从没见过的交通工具！',
    hint: '它可以有轮子、翅膀，也可以在水下前进。',
    emoji: '🐧',
    guide: ChallengeGuideKind.penguinRide,
  ),
  DailyChallenge(
    id: 'cloud-friend',
    title: '云朵里的朋友',
    story: '一朵云轻轻打开了门，里面传来笑声。',
    prompt: '画出住在云朵里的神秘朋友！',
    hint: '它可能有很多只眼睛，也可能软绵绵的。',
    emoji: '☁️',
    guide: ChallengeGuideKind.cloudFriend,
  ),
  DailyChallenge(
    id: 'half-butterfly',
    title: '另一半蝴蝶',
    story: '蝴蝶的一边翅膀藏进了魔法森林。',
    prompt: '画出另一边翅膀，也可以创造完全不同的花纹！',
    hint: '两边可以对称，也可以一边白天、一边夜晚。',
    emoji: '🦋',
    guide: ChallengeGuideKind.halfButterfly,
  ),
  DailyChallenge(
    id: 'funny-monster',
    title: '怪兽的新鞋',
    story: '圆滚滚的小怪兽想去跳舞，可它还没有脚。',
    prompt: '给怪兽画上有趣的腿和最酷的鞋子！',
    hint: '腿的数量由你决定，鞋子也可以会发光。',
    emoji: '👾',
    guide: ChallengeGuideKind.funnyMonster,
  ),
  DailyChallenge(
    id: 'ocean-window',
    title: '海底小窗户',
    story: '潜水艇的窗外闪过一个从没见过的影子。',
    prompt: '画出窗外的海底奇遇！',
    hint: '可以加入发光的鱼、宝藏或海底城市。',
    emoji: '🐠',
    guide: ChallengeGuideKind.oceanWindow,
  ),
  DailyChallenge(
    id: 'moon-home',
    title: '月亮上的家',
    story: '月亮邀请你留下来过夜，可这里还没有房子。',
    prompt: '设计一座只属于月亮的奇妙小屋！',
    hint: '想想低重力的门、窗户和月亮床。',
    emoji: '🌙',
    guide: ChallengeGuideKind.moonHome,
  ),
  DailyChallenge(
    id: 'robot-friend',
    title: '机器人的好朋友',
    story: '小机器人一个人坐在工作台上，有点孤单。',
    prompt: '为它创造一个特别的新朋友！',
    hint: '朋友可以是动物、植物，也可以是一件物品。',
    emoji: '🤖',
    guide: ChallengeGuideKind.robotFriend,
  ),
  DailyChallenge(
    id: 'secret-tree',
    title: '树洞里的世界',
    story: '老树的树洞后面，竟然还有一扇小门。',
    prompt: '打开小门，画出藏在里面的世界！',
    hint: '那里可以住着精灵，也可以是一座糖果城。',
    emoji: '🌳',
    guide: ChallengeGuideKind.secretTree,
  ),
  DailyChallenge(
    id: 'space-pet',
    title: '太空宠物',
    story: '飞船收到一颗会蹦蹦跳跳的神秘信号。',
    prompt: '画出发出信号的可爱太空宠物！',
    hint: '想想它有几只脚、吃什么、住在哪里。',
    emoji: '🪐',
    guide: ChallengeGuideKind.spacePet,
  ),
  DailyChallenge(
    id: 'rainy-day',
    title: '雨天变身派对',
    story: '雨滴落下来，地上的小水坑突然有了表情。',
    prompt: '把雨天变成一场热闹的变身派对！',
    hint: '给雨滴加表情，再画雨伞、靴子或彩虹。',
    emoji: '🌧️',
    guide: ChallengeGuideKind.rainyDay,
  ),
];

const challengeMagicTasks = <String>[
  '只能使用三种颜色',
  '让画里出现一颗星星',
  '加入两个可爱贴纸',
  '给主角戴上一顶帽子',
  '画一个会飞的东西',
  '藏进一个爱心图案',
  '使用一次动物印章',
];

DailyChallenge challengeForDate(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final index = day.difference(DateTime(2024)).inDays.abs();
  return dailyChallenges[index % dailyChallenges.length];
}
