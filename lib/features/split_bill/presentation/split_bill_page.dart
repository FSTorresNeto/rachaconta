import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../data/sample_bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/models/bill_item.dart';
import '../domain/models/person.dart';
import '../domain/models/person_breakdown.dart';

class SplitBillHomePage extends StatefulWidget {
  const SplitBillHomePage({super.key});

  @override
  State<SplitBillHomePage> createState() => _SplitBillHomePageState();
}

class _SplitBillHomePageState extends State<SplitBillHomePage> {
  int _selectedIndex = 0;
  bool _includeServiceFee = true;
  double _serviceFeePercent = 10.0;

  late List<Person> _people;
  late List<BillItem> _items;

  @override
  void initState() {
    super.initState();
    _loadDefaultScenario();
  }

  /// Carrega o exemplo prático: 10 pessoas na mesa, pizza para 5 e suco para 2
  void _loadDefaultScenario() {
    final sample = SampleBill.create();
    _people = sample.people;
    _items = sample.items;
  }

  String _formatBRL(double value) => formatBrl(value);

  // ==========================================
  // CÁLCULOS FINANCEIROS
  // ==========================================

  BillCalculator get _calculator => BillCalculator(
        people: _people,
        items: _items,
        includeServiceFee: _includeServiceFee,
        serviceFeePercent: _serviceFeePercent,
      );

  double get _subtotalAll => _calculator.subtotal;

  double get _unassignedTotal => _calculator.unassignedTotal;

  double get _serviceFeeTotal => _calculator.serviceFeeTotal;

  double get _grandTotal => _subtotalAll + _serviceFeeTotal;

  List<PersonBreakdown> get _breakdowns => _calculator.breakdowns;

  // ==========================================
  // AÇÕES E DIÁLOGOS
  // ==========================================

  void _togglePersonInItem(BillItem item, String personId) {
    setState(() {
      if (item.sharedByIds.contains(personId)) {
        item.sharedByIds.remove(personId);
      } else {
        item.sharedByIds.add(personId);
      }
    });
  }

  void _selectAllForItem(BillItem item) {
    setState(() {
      item.sharedByIds.addAll(_people.map((p) => p.id));
    });
  }

  void _clearAllForItem(BillItem item) {
    setState(() {
      item.sharedByIds.clear();
    });
  }

  void _showAddItemSheet() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final selectedIds = _people.map((p) => p.id).toSet();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              top: false,
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.viewInsetsOf(ctx).bottom + 12,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Adicionar Item à Conta',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o nome do item.';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Nome do item (ex: Pizza Calabresa)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*[,.]?\d{0,2}'),
                            ),
                          ],
                          validator: (value) {
                            final normalized =
                                value?.trim().replaceAll(',', '.') ?? '';
                            final price = double.tryParse(normalized);
                            if (normalized.isEmpty) {
                              return 'Informe o valor do item.';
                            }
                            if (price == null || price <= 0) {
                              return 'Informe um valor maior que zero.';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Valor total do item (R\$)',
                            hintText: '0,00',
                            prefixText: 'R\$ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Quem consumiu? (${selectedIds.length}/${_people.length})',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Row(
                              children: [
                                TextButton(
                                  onPressed: () => setModalState(() {
                                    selectedIds
                                        .addAll(_people.map((p) => p.id));
                                  }),
                                  child: const Text('Todos'),
                                ),
                                TextButton(
                                  onPressed: () => setModalState(() {
                                    selectedIds.clear();
                                  }),
                                  child: const Text('Ninguém'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _people.map((person) {
                            final isSelected = selectedIds.contains(person.id);
                            return FilterChip(
                              label: Text(person.name),
                              selected: isSelected,
                              onSelected: (val) {
                                setModalState(() {
                                  if (val) {
                                    selectedIds.add(person.id);
                                  } else {
                                    selectedIds.remove(person.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            final name = nameController.text.trim();
                            final priceText = priceController.text
                                .trim()
                                .replaceAll(',', '.');
                            final price = double.tryParse(priceText) ?? 0.0;

                            setState(() {
                              _items.add(
                                BillItem(
                                  id: DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString(),
                                  name: name,
                                  price: price,
                                  sharedByIds: selectedIds,
                                ),
                              );
                            });
                            Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Salvar Item'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddPersonDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova Pessoa na Mesa'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Digite o nome...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              setState(() {
                _people.add(
                  Person(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    color: SampleBill.avatarColors[
                        _people.length % SampleBill.avatarColors.length],
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _copySummaryToClipboard() {
    final buffer = StringBuffer();
    buffer.writeln('🧾 *RESUMO DA CONTA - RACHACONTA PRO*');
    buffer.writeln('------------------------------------');

    for (final b in _breakdowns) {
      if (b.total > 0) {
        buffer.writeln('👤 *${b.person.name}*: ${_formatBRL(b.total)}');
        for (final item in b.items) {
          buffer.writeln(
            '   • ${item.itemName} (1/${item.splitCount}): ${_formatBRL(item.share)}',
          );
        }
        if (_includeServiceFee) {
          buffer.writeln(
            '   • Taxa (${_serviceFeePercent.toStringAsFixed(0)}%): ${_formatBRL(b.serviceFee)}',
          );
        }
        buffer.writeln();
      }
    }

    buffer.writeln('------------------------------------');
    buffer.writeln('Subtotal: ${_formatBRL(_subtotalAll)}');
    if (_includeServiceFee) {
      buffer.writeln(
        'Serviço (${_serviceFeePercent.toStringAsFixed(0)}%): ${_formatBRL(_serviceFeeTotal)}',
      );
    }
    buffer.writeln('💰 *TOTAL GERAL: ${_formatBRL(_grandTotal)}*');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resumo copiado! Pronto para colar no WhatsApp.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // INTERFACE (UI)
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RachaConta Pro',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
                ),
                Text(
                  'Divisão justa por item + taxa de serviço',
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Restaurar exemplo (10 pessoas)',
            onPressed: () {
              setState(_loadDefaultScenario);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Exemplo de 10 pessoas restaurado!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Cartão Superior Fixo com Total Geral e Taxa
          _buildTopSummaryBanner(colorScheme),

          // Conteúdo da Aba Selecionada
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _buildItemsTab(colorScheme),
                _buildPeopleTab(colorScheme),
                _buildSummaryTab(colorScheme),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _showAddItemSheet,
              icon: const Icon(Icons.add),
              label: const Text('Novo Item'),
            )
          : _selectedIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: _showAddPersonDialog,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Nova Pessoa'),
                )
              : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: 'Itens (${_items.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.group_outlined),
            selectedIcon: const Icon(Icons.group),
            label: 'Mesa (${_people.length})',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Resumo',
          ),
        ],
      ),
    );
  }

  Widget _buildTopSummaryBanner(ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _includeServiceFee
                    ? 'TOTAL COM ${_serviceFeePercent.toStringAsFixed(0)}% SERVIÇO'
                    : 'TOTAL SEM TAXA',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatBRL(_grandTotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Consumo: ${_formatBRL(_subtotalAll)} + Taxa: ${_formatBRL(_serviceFeeTotal)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text(
                  '${_serviceFeePercent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: _includeServiceFee,
                  activeThumbColor: Colors.white,
                  activeTrackColor: Colors.tealAccent.shade700,
                  onChanged: (val) => setState(() => _includeServiceFee = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ABA 1: ITENS E DIVISÃO POR PESSOA
  // ==========================================

  Widget _buildItemsTab(ColorScheme colorScheme) {
    if (_items.isEmpty) {
      return const Center(
        child: Text('Nenhum item cadastrado. Toque em "Novo Item".'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final splitCount = item.sharedByIds.length;
        final unitValue = splitCount > 0 ? item.price / splitCount : 0.0;

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color:
                  splitCount == 0 ? Colors.red.shade300 : Colors.grey.shade200,
            ),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            splitCount > 0
                                ? 'Dividido para $splitCount de ${_people.length} pessoas • ${_formatBRL(unitValue)} / pessoa'
                                : '⚠️ Ninguém selecionado para pagar este item!',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: splitCount > 0
                                  ? colorScheme.primary
                                  : Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatBRL(item.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setState(() => _items.removeAt(index));
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Toque para marcar quem consumiu:',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _selectAllForItem(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              'Todos',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const Text('•',
                            style: TextStyle(color: Colors.black26)),
                        InkWell(
                          onTap: () => _clearAllForItem(item),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              'Limpar',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _people.map((person) {
                    final selected = item.sharedByIds.contains(person.id);
                    return FilterChip(
                      label: Text(
                        person.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      selected: selected,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => _togglePersonInItem(item, person.id),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // ABA 2: PESSOAS NA MESA
  // ==========================================

  Widget _buildPeopleTab(ColorScheme colorScheme) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _people.length,
      itemBuilder: (context, index) {
        final person = _people[index];
        final breakdown = _breakdowns[index];

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: person.color,
              child: Text(
                person.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              person.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${breakdown.items.length} ${breakdown.items.length == 1 ? 'item' : 'itens'} • Total: ${_formatBRL(breakdown.total)}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.person_remove_outlined, color: Colors.red),
              onPressed: () {
                setState(() {
                  for (final item in _items) {
                    item.sharedByIds.remove(person.id);
                  }
                  _people.removeAt(index);
                });
              },
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // ABA 3: RESUMO INDIVIDUAL E TAXA DE SERVIÇO
  // ==========================================

  Widget _buildSummaryTab(ColorScheme colorScheme) {
    final breakdowns = _breakdowns;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (_unassignedTotal > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Atenção: Existem ${_formatBRL(_unassignedTotal)} em itens sem nenhuma pessoa marcada na aba "Itens".',
                    style: TextStyle(color: Colors.red.shade900, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

        // Controle da porcentagem da taxa de serviço
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Taxa de Serviço (Gorjeta)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Switch(
                      value: _includeServiceFee,
                      onChanged: (v) => setState(() => _includeServiceFee = v),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'O valor total da taxa é dividido igualmente entre todas as pessoas, mesmo sem consumo de itens.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
                if (_includeServiceFee) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: _serviceFeePercent,
                          min: 0,
                          max: 20,
                          divisions: 20,
                          label: '${_serviceFeePercent.toStringAsFixed(0)}%',
                          onChanged: (v) =>
                              setState(() => _serviceFeePercent = v),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_serviceFeePercent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Lista expansível por pessoa mostrando o extrato detalhado
        ...breakdowns.map((b) {
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: ExpansionTile(
              shape: const Border(),
              leading: CircleAvatar(
                backgroundColor: b.person.color,
                child: Text(
                  b.person.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                b.person.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Consumo: ${_formatBRL(b.subtotal)}'
                '${_includeServiceFee ? ' + ${_serviceFeePercent.toStringAsFixed(0)}%: ${_formatBRL(b.serviceFee)}' : ''}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Text(
                _formatBRL(b.total),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: colorScheme.primary,
                ),
              ),
              children: [
                const Divider(height: 1),
                if (b.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Nenhum item consumido por esta pessoa.',
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        ...b.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.itemName} (1/${item.splitCount})',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                Text(
                                  _formatBRL(item.share),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_includeServiceFee) ...[
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Taxa de serviço (${_serviceFeePercent.toStringAsFixed(0)}%)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                _formatBRL(b.serviceFee),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          );
        }),

        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _copySummaryToClipboard,
          icon: const Icon(Icons.copy_all),
          label: const Text('Copiar Resumo para WhatsApp'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
