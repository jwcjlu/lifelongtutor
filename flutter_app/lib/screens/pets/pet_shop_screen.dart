import 'package:flutter/material.dart';

class PetShopScreen extends StatefulWidget {
  const PetShopScreen({
    super.key,
    this.onOpenHome,
    this.onOpenCourse,
    this.onOpenExam,
    this.onOpenArchive,
    this.onOpenMine,
  });

  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenCourse;
  final VoidCallback? onOpenExam;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onOpenMine;

  @override
  State<PetShopScreen> createState() => _PetShopScreenState();
}

class _ShopItem {
  const _ShopItem({
    required this.keyName,
    required this.name,
    required this.price,
    required this.emoji,
  });

  final String keyName;
  final String name;
  final int price;
  final String emoji;
}

class _PetShopScreenState extends State<PetShopScreen> {
  static const _catalog = <String, List<_ShopItem>>{
    '皮肤': [
      _ShopItem(keyName: 'starskin', name: '星空小龙', price: 20, emoji: '🐉'),
      _ShopItem(keyName: 'rainbow', name: '彩虹鳞片', price: 25, emoji: '🌈'),
      _ShopItem(keyName: 'mech', name: '机甲火龙', price: 30, emoji: '🤖'),
      _ShopItem(keyName: 'bubble', name: '海洋泡泡', price: 15, emoji: '🫧'),
    ],
    '配饰': [
      _ShopItem(keyName: 'gradcap', name: '博士帽', price: 8, emoji: '🎓'),
      _ShopItem(keyName: 'scarf', name: '星光围巾', price: 5, emoji: '🧣'),
      _ShopItem(keyName: 'crown', name: '小皇冠', price: 10, emoji: '👑'),
      _ShopItem(keyName: 'magicglasses', name: '魔法眼镜', price: 12, emoji: '👓'),
    ],
    '玩具': [
      _ShopItem(keyName: 'abacus', name: '算盘积木', price: 6, emoji: '🧮'),
      _ShopItem(keyName: 'frisbee', name: '魔法飞盘', price: 8, emoji: '🥏'),
      _ShopItem(keyName: 'ball', name: '彩虹皮球', price: 5, emoji: '⚽'),
      _ShopItem(keyName: 'pinwheel', name: '小风车', price: 4, emoji: '🎐'),
    ],
    '特效': [
      _ShopItem(keyName: 'firework', name: '烟花庆祝', price: 18, emoji: '🎆'),
      _ShopItem(keyName: 'trail', name: '星星拖尾', price: 15, emoji: '✨'),
      _ShopItem(keyName: 'heartaura', name: '爱心光环', price: 12, emoji: '💖'),
      _ShopItem(keyName: 'lightning', name: '闪电冲刺', price: 20, emoji: '⚡'),
    ],
  };

  int _stars = 380;
  String _tab = '皮肤';
  String? _previewName;
  final Map<String, String> _owned = {
    '皮肤/星空小龙': 'equipped',
    '皮肤/彩虹鳞片': 'owned',
    '配饰/星光围巾': 'owned',
    '配饰/魔法眼镜': 'owned',
    '玩具/彩虹皮球': 'owned',
    '特效/星星拖尾': 'owned',
  };

  String _status(String cat, String name) => _owned['$cat/$name'] ?? 'buy';

  String? _equippedName(String cat) {
    for (final item in _catalog[cat]!) {
      if (_status(cat, item.name) == 'equipped') {
        return item.name;
      }
    }
    return null;
  }

  String get _outfitLabel {
    if (_previewName != null) {
      return '试穿预览：$_previewName';
    }
    final parts = <String>[_equippedName('皮肤') ?? '火焰色'];
    final acc = _equippedName('配饰');
    final toy = _equippedName('玩具');
    if (acc != null) {
      parts.add(acc);
    }
    if (toy != null) {
      parts.add(toy);
    }
    return '当前装扮：${parts.join(' · ')}';
  }

  void _preview(_ShopItem item) {
    setState(() => _previewName = item.name);
  }

  void _act(_ShopItem item) {
    final status = _status(_tab, item.name);
    if (status == 'buy') {
      if (_stars < item.price) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('星星不够啦，完成学习任务可以获得更多星星')),
        );
        return;
      }
      _stars -= item.price;
      _owned['$_tab/${item.name}'] = 'owned';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('兑换成功：${item.name} −${item.price} ★')),
      );
    }
    if (status == 'buy' || status == 'owned') {
      for (final other in _catalog[_tab]!) {
        if (_status(_tab, other.name) == 'equipped') {
          _owned['$_tab/${other.name}'] = 'owned';
        }
      }
      _owned['$_tab/${item.name}'] = 'equipped';
      if (status == 'owned') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已装备：${item.name}')),
        );
      }
    }
    if (status == 'equipped') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} 正在装备中')),
      );
    }
    setState(() => _previewName = null);
  }

  @override
  Widget build(BuildContext context) {
    final items = _catalog[_tab]!;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  ),
                  const Expanded(
                    child: Text(
                      '宠物商店',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFFB23F),
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$_stars',
                          style: const TextStyle(
                            color: Color(0xFFE08E12),
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  Container(
                    height: 170,
                    padding: const EdgeInsets.fromLTRB(10, 0, 18, 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFEFE3), Color(0xFFFFE3D0)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text('🐉', style: TextStyle(fontSize: 64)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '小火 · 数学龙',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _outfitLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFFF7A66),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '👆 点击商品可预览试穿',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7A726A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECE3),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        for (final tab in _catalog.keys)
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _tab = tab;
                                _previewName = null;
                              }),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _tab == tab
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  tab,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _tab == tab
                                        ? const Color(0xFFFF7A66)
                                        : const Color(0xFF7A726A),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final status = _status(_tab, item.name);
                      final preview = _previewName == item.name;
                      final equipped = status == 'equipped';
                      final label = equipped
                          ? '装备中'
                          : status == 'owned'
                              ? '已拥有 · 装备'
                              : '立即兑换';
                      final btnBg = equipped
                          ? const Color(0xFFDFF6EC)
                          : status == 'owned'
                              ? const Color(0xFFE7F0FF)
                              : _stars < item.price
                                  ? const Color(0xFFF3ECE3)
                                  : const Color(0xFFFFB23F);
                      final btnFg = equipped
                          ? const Color(0xFF219A72)
                          : status == 'owned'
                              ? const Color(0xFF3F7DF6)
                              : _stars < item.price
                                  ? const Color(0xFFA89F95)
                                  : Colors.white;
                      return GestureDetector(
                        onTap: () => _preview(item),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: equipped
                                  ? const Color(0xFF2FB98A)
                                  : preview
                                      ? const Color(0xFFFFB23F)
                                      : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF6EC),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  item.emoji,
                                  style: const TextStyle(fontSize: 36),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Color(0xFFFFB23F),
                                    size: 13,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${item.price}',
                                    style: const TextStyle(
                                      color: Color(0xFFE08E12),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _act(item),
                                child: Container(
                                  width: double.infinity,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: btnBg,
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: btnFg,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '星星通过完成学习任务获得，兑换后可随时更换装扮',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFA89F95),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            _ShopBottomNav(
              onHome: widget.onOpenHome ?? () => Navigator.of(context).maybePop(),
              onCourse: widget.onOpenCourse,
              onExam: widget.onOpenExam,
              onArchive: widget.onOpenArchive,
              onMine: widget.onOpenMine,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopBottomNav extends StatelessWidget {
  const _ShopBottomNav({
    this.onHome,
    this.onCourse,
    this.onExam,
    this.onArchive,
    this.onMine,
  });

  final VoidCallback? onHome;
  final VoidCallback? onCourse;
  final VoidCallback? onExam;
  final VoidCallback? onArchive;
  final VoidCallback? onMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(icon: Icons.home_outlined, label: '首页', onTap: onHome),
            _NavItem(
              icon: Icons.menu_book_outlined,
              label: '课程',
              onTap: onCourse,
            ),
            Expanded(
              child: GestureDetector(
                onTap: onExam,
                child: const Column(
                  children: [
                    SizedBox(height: 8),
                    Icon(Icons.photo_camera, color: Color(0xFFFF7A66)),
                    Text(
                      '拍试卷',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA89F95)),
                    ),
                  ],
                ),
              ),
            ),
            _NavItem(
              icon: Icons.emoji_events_outlined,
              label: '成就',
              onTap: onArchive,
            ),
            _NavItem(icon: Icons.person_outline, label: '我的', onTap: onMine),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 6),
            Icon(icon, color: Color(0xFFA89F95), size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFA89F95),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
