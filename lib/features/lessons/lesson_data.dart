
import 'package:flutter/material.dart';


import 'package:lovable_little_artist/shared/theme/palette.dart';

enum LessonArt { cat, dinosaur, car, lantern }

class LessonStep {
  const LessonStep(
    this.title,
    this.description,
    this.tip, {
    required this.storyBeat,
    required this.response,
  });

  final String title;
  final String description;
  final String tip;
  final String storyBeat;
  final String response;
}

class DrawingLesson {
  const DrawingLesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.duration,
    required this.color,
    required this.icon,
    required this.art,
    required this.steps,
    required this.storyTitle,
    required this.storyIntro,
    required this.storyPrompt,
    required this.completionTitle,
    required this.completionStory,
    this.ageGroup = '6-8岁',
    this.difficulty = '入门',
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String duration;
  final Color color;
  final IconData icon;
  final LessonArt art;
  final List<LessonStep> steps;
  final String storyTitle;
  final String storyIntro;
  final String storyPrompt;
  final String completionTitle;
  final String completionStory;
  final String ageGroup;
  final String difficulty;
}

const drawingLessons = [
  DrawingLesson(
    id: 'round-cat',
    title: '圆脸小猫',
    subtitle: '用圆形和三角形画一只萌萌的小猫',
    category: '可爱动物',
    duration: '约 6 分钟',
    color: kMint,
    icon: Icons.pets_rounded,
    art: LessonArt.cat,
    storyTitle: '月光窗台音乐会',
    storyIntro: '今晚窗台上有一场很小很小的音乐会，圆脸小猫想第一个登台。',
    storyPrompt: '帮小猫准备好圆圆的脸、软软的耳朵和开心的笑容。',
    completionTitle: '小猫登台啦',
    completionStory: '月光落在窗台上，小猫带着你画出的笑脸唱起了第一首歌。',
    ageGroup: '3-5岁',
    difficulty: '入门',
    steps: [
      LessonStep(
        '画一个大圆',
        '先画一个大大的圆，做小猫的脑袋。',
        '慢慢转动手腕，圆不需要特别完美。',
        storyBeat: '小猫从月光里探出圆圆的脑袋。',
        response: '画室伙伴点点头：这个圆像一颗暖暖的小月亮。',
      ),
      LessonStep(
        '添上三角耳朵',
        '在圆形上方画两个小三角形。',
        '两只耳朵一高一低也很可爱。',
        storyBeat: '小猫竖起耳朵，听见远处的铃声。',
        response: '太好了，小猫已经听见音乐会开始的声音。',
      ),
      LessonStep(
        '画弯弯的眼睛',
        '加上眼睛和一个小鼻子。',
        '像画两个月牙一样画眼睛。',
        storyBeat: '它眯起眼睛，准备唱第一句。',
        response: '这双眼睛真温柔，故事开始有表情了。',
      ),
      LessonStep(
        '加上笑脸和胡须',
        '最后画嘴巴和三根长胡须。',
        '选喜欢的颜色，再加一点腮红吧。',
        storyBeat: '胡须轻轻摆动，小猫向观众鞠躬。',
        response: '完成啦，小猫已经准备好登上窗台。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'little-dinosaur',
    title: '快乐小恐龙',
    subtitle: '从椭圆开始，画一只温柔的小恐龙',
    category: '恐龙世界',
    duration: '约 8 分钟',
    color: kPeach,
    icon: Icons.park_rounded,
    art: LessonArt.dinosaur,
    storyTitle: '小恐龙去找星星',
    storyIntro: '山谷黑下来以后，小恐龙听说有一颗星星掉在了草地上。',
    storyPrompt: '陪它长出身体、脖子、脚步和勇敢的笑脸，一起出发找星星。',
    completionTitle: '星星被找到了',
    completionStory: '小恐龙抬头一看，原来最亮的星星就藏在你的画里。',
    ageGroup: '6-8岁',
    difficulty: '进阶',
    steps: [
      LessonStep(
        '画椭圆身体',
        '横着画一个胖胖的椭圆。',
        '椭圆越饱满，小恐龙越可爱。',
        storyBeat: '小恐龙背起小包，圆圆的身体装满勇气。',
        response: '这一步很稳，小恐龙已经站在故事开头了。',
      ),
      LessonStep(
        '加上脑袋和脖子',
        '从身体向上画长脖子和小脑袋。',
        '用一条柔软的弧线连接身体。',
        storyBeat: '它伸长脖子，想看见草地尽头的星光。',
        response: '好棒，这条弧线让小恐龙真的抬起头了。',
      ),
      LessonStep(
        '添四条腿和尾巴',
        '画短短的腿，再加一条长尾巴。',
        '脚掌可以画成圆圆的小方块。',
        storyBeat: '四只小脚踩过草叶，尾巴轻轻保持平衡。',
        response: '现在它可以出发了，每一步都很勇敢。',
      ),
      LessonStep(
        '画背刺和表情',
        '沿背部加三角背刺，再画笑脸。',
        '背刺可以大小不一样。',
        storyBeat: '它笑着发现：星星正在前方闪呀闪。',
        response: '故事亮起来了，小恐龙看见星星了。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'tiny-car',
    title: '出发吧小汽车',
    subtitle: '组合方形和圆形，画自己的小汽车',
    category: '交通工具',
    duration: '约 7 分钟',
    color: kButter,
    icon: Icons.directions_car_rounded,
    art: LessonArt.car,
    storyTitle: '彩虹信件快快送',
    storyIntro: '清晨的小路上，有一封彩虹信要送到山坡另一边。',
    storyPrompt: '画出车身、车顶、轮子和灯光，让小汽车把惊喜送到朋友手里。',
    completionTitle: '彩虹信送到啦',
    completionStory: '小汽车按响轻轻的喇叭，朋友打开信，彩虹从纸里跑了出来。',
    ageGroup: '6-8岁',
    difficulty: '入门',
    steps: [
      LessonStep(
        '画长方形车身',
        '先画一个圆角长方形。',
        '车头可以稍微高一点。',
        storyBeat: '小汽车把彩虹信放进车厢，准备出发。',
        response: '车身画好了，彩虹信有地方坐了。',
      ),
      LessonStep(
        '加上车顶',
        '在车身上画一个梯形车顶。',
        '给车顶留出两扇窗的位置。',
        storyBeat: '车顶挡住晨雾，窗户看见弯弯的小路。',
        response: '这个车顶很可靠，旅程不怕小雨了。',
      ),
      LessonStep(
        '画两个轮子',
        '在车身下方画两个圆形轮子。',
        '让两个轮子差不多大。',
        storyBeat: '轮子转起来，石子路也变成节奏。',
        response: '出发！两个轮子正在带故事往前走。',
      ),
      LessonStep(
        '装饰车窗和车灯',
        '画上车窗、车灯和喜欢的花纹。',
        '给小汽车取一个名字吧。',
        storyBeat: '车灯亮起，彩虹信马上就要送到。',
        response: '小汽车有了自己的性格，像真正的故事主角。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'red-lantern',
    title: '圆圆红灯笼',
    subtitle: '用弧线画一个喜气洋洋的小灯笼',
    category: '节日快乐',
    duration: '约 6 分钟',
    color: kRose,
    icon: Icons.celebration_rounded,
    art: LessonArt.lantern,
    storyTitle: '点亮节日夜',
    storyIntro: '节日夜的街角有一点暗，小画室伙伴想挂起一盏会讲故事的灯笼。',
    storyPrompt: '用弧线、提绳、流苏和花纹，把夜晚一点一点照亮。',
    completionTitle: '灯笼讲起故事',
    completionStory: '灯笼亮了起来，街角的人都停下脚步，看见光里有你的线条。',
    ageGroup: '9-12岁',
    difficulty: '挑战',
    steps: [
      LessonStep(
        '画灯笼肚子',
        '画一个竖着的胖椭圆。',
        '上下稍窄，中间圆鼓鼓。',
        storyBeat: '灯笼先有了一个能装下光的肚子。',
        response: '这个形状很饱满，里面好像已经有一点亮了。',
      ),
      LessonStep(
        '加上顶盖和底座',
        '在椭圆上下各画一个小长方形。',
        '让顶盖和底座对齐。',
        storyBeat: '顶盖轻轻扣上，光就不会跑丢。',
        response: '结构站稳了，这盏灯笼可以被挂起来。',
      ),
      LessonStep(
        '画提绳和流苏',
        '上面添提绳，下面添长流苏。',
        '流苏可以画得轻轻摆动。',
        storyBeat: '晚风一吹，流苏开始替灯笼跳舞。',
        response: '流苏让画面动起来了，像一页真正的绘本。',
      ),
      LessonStep(
        '加花纹和光芒',
        '在灯笼上画弧线，再添几颗小星星。',
        '最后涂上最喜庆的颜色。',
        storyBeat: '花纹亮起，整条街都看见了温暖的光。',
        response: '完成啦，你把节日夜点亮了。',
      ),
    ],
  ),
];
