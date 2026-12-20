import 'package:flutter/material.dart';

import '../../models/pet.dart';
import 'pet_shop_screen.dart';

typedef PetLoader = Future<PetCollection> Function();
typedef PetFeeder = Future<Pet> Function(String subject);
typedef PetAdopter = Future<Pet> Function({
  required String subject,
  required String species,
  required String name,
});

class PetHomeScreen extends StatefulWidget {
  const PetHomeScreen({
    super.key,
    required this.loadPets,
    required this.feedPet,
    this.adoptPet,
  });

  final PetLoader loadPets;
  final PetFeeder feedPet;
  final PetAdopter? adoptPet;

  @override
  State<PetHomeScreen> createState() => _PetHomeScreenState();
}

class _PetHomeScreenState extends State<PetHomeScreen> {
  late Future<PetCollection> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = widget.loadPets();
  }

  Future<void> _reload() async {
    setState(() {
      _future = widget.loadPets();
    });
    await _future;
  }

  Future<void> _feed(String subject) async {
    try {
      await widget.feedPet(subject);
      _message = null;
      await _reload();
    } catch (_) {
      setState(() => _message = '现在没有食物，先去学习赚一点吧。');
    }
  }

  Future<void> _adoptMathPet() async {
    final adopt = widget.adoptPet;
    if (adopt == null) {
      return;
    }
    await adopt(subject: 'math', species: 'dragon', name: '小火');
    await _reload();
  }

  String _speciesLabel(Pet pet) {
    switch (pet.species) {
      case 'dragon':
        return '数学龙';
      case 'cat':
        return '语文猫';
      case 'parrot':
        return '英语鹦鹉';
      default:
        return pet.species;
    }
  }

  String _stageLabel(String stage) {
    switch (stage) {
      case 'egg':
        return '蛋';
      case 'baby':
        return '幼年期';
      case 'child':
        return '童年期';
      case 'teen':
        return '少年期';
      case 'adult':
        return '成年期';
      case 'mythic':
        return '神话期';
      default:
        return stage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: FutureBuilder<PetCollection>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('宠物信息加载失败。'));
          }
          final collection = snapshot.data!;
          final pets = collection.pets.values.toList();
          if (pets.isEmpty) {
            return SafeArea(
              child: Center(
                child: FilledButton(
                  onPressed: widget.adoptPet == null ? null : _adoptMathPet,
                  child: const Text('领养数学宠物小火'),
                ),
              ),
            );
          }
          final pet = pets.first;
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFEFE3), Color(0xFFFFE6D6)],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Color(0xFF2E2A26),
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              '宠物详情',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      Text(
                        '${pet.name} · ${_speciesLabel(pet)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lv.${pet.level} · ${_stageLabel(pet.stage)}',
                        style: const TextStyle(
                          color: Color(0xFFFF7A66),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 130,
                        height: 130,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('🐉', style: TextStyle(fontSize: 64)),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '点一点，${pet.name}会跳舞',
                          style: const TextStyle(
                            color: Color(0xFFFF7A66),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          _StatRow(
                            label: '经验值',
                            value: pet.experience / 200,
                            text: '${pet.experience}/200',
                            color: const Color(0xFFFFB23F),
                          ),
                          const SizedBox(height: 10),
                          _StatRow(
                            label: '开心值',
                            value: pet.happiness / 100,
                            text: '${pet.happiness}/100',
                            color: const Color(0xFFFF7A66),
                          ),
                          const Divider(height: 20),
                          const Text(
                            '数学成就：已掌握 5 个知识点 · 学习 320 分钟',
                            style: TextStyle(
                              color: Color(0xFF7A726A),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '外观收集',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        _LookChip(
                          name: '火焰色',
                          status: '已拥有',
                          color: Color(0xFFFF7A59),
                        ),
                        SizedBox(width: 8),
                        _LookChip(
                          name: '星星花纹',
                          status: '已拥有',
                          color: Color(0xFFFFD27A),
                        ),
                        SizedBox(width: 8),
                        _LookChip(
                          name: '彩虹色',
                          status: '未解锁',
                          color: Color(0xFFCFC4F7),
                          locked: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PetShopScreen(),
                          ),
                        );
                      },
                      child: const Row(
                        children: [
                          Expanded(
                            child: Text(
                              '宠物商店',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '★ 380 颗星星 ›',
                            style: TextStyle(
                              color: Color(0xFFE08E12),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        _ShopItem(name: '眼镜', price: '3', bg: Color(0xFFE7F0FF)),
                        SizedBox(width: 8),
                        _ShopItem(name: '围巾', price: '5', bg: Color(0xFFFFE9E4)),
                        SizedBox(width: 8),
                        _ShopItem(name: '皇冠', price: '10', bg: Color(0xFFFFF2D9)),
                        SizedBox(width: 8),
                        _ShopItem(name: '星空龙', price: '20', bg: Color(0xFFEEE9FF)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFF7A66),
                              side: const BorderSide(
                                color: Color(0xFFFF7A66),
                                width: 2,
                              ),
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: Text('和${pet.name}玩'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _feed(pet.subject),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFFB23F),
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: Text('喂食 × ${collection.petFood}'),
                          ),
                        ),
                      ],
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 8),
                      Text(_message!, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 12),
                    const Text(
                      '宠物只奖不罚：不学习也不会饿坏，学习了会更开心',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFA89F95), fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '食物 ${collection.petFood}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFA89F95)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.text,
    required this.color,
  });

  final String label;
  final double value;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 9,
              backgroundColor: const Color(0xFFF3ECE3),
              color: color,
            ),
          ),
        ),
        SizedBox(
          width: 58,
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Color(0xFF7A726A), fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _LookChip extends StatelessWidget {
  const _LookChip({
    required this.name,
    required this.status,
    required this.color,
    this.locked = false,
  });

  final String name;
  final String status;
  final Color color;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: locked ? const Color(0xFFF0E6DA) : const Color(0xFF2FB98A),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: locked
                  ? const Icon(Icons.lock, color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: locked
                          ? const Color(0xFFA89F95)
                          : const Color(0xFF2E2A26),
                    ),
                  ),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      color: locked
                          ? const Color(0xFFA89F95)
                          : const Color(0xFF219A72),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopItem extends StatelessWidget {
  const _ShopItem({
    required this.name,
    required this.price,
    required this.bg,
  });

  final String name;
  final String price;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 4),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              '★ $price',
              style: const TextStyle(
                color: Color(0xFFE08E12),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
