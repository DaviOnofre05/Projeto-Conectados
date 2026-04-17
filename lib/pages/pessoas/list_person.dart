import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_model.dart';
import 'package:app_conectados/repository/people_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ListPeople extends StatefulWidget {
  const ListPeople({super.key});

  @override
  State<ListPeople> createState() => _ListPeopleState();
}

class _ListPeopleState extends State<ListPeople> {
  List<Map>? filteredPeople;
  bool _isLoading = true;

  final PeopleRepository repository = getIt.get();

  Future<void> _select() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      await repository.select();
    } catch (e) {
      if (mounted) {
        CustomPopupAlert.snackBar(
          "Erro ao carregar as pessoas",
          backgroundColor: Colors.red,
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSearch(String value) async {
    if (value.isEmpty) {
      setState(() {
        filteredPeople = null;
      });
      return;
    }
    setState(() {
      filteredPeople = repository.people.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _goTo(String route) => context.go(route);

  @override
  void initState() {
    super.initState();
    _select();
  }

  @override
  Widget build(BuildContext context) {
    return ListModel(
      listNotifier: repository,
      title: "Pessoas",
      isLoading: _isLoading,
      list: repository.people,
      onEdit: (id) => _goTo(Routes.personPath(id)),
      onSearch: (value) => _onSearch(value),
      emptyMessage: "Nenhuma pessoa encontrada.",
      filteredList: filteredPeople,
      showDeleteButton: false,
      showAddButton: AuthProvider.instance.hasPermission(1007),
      onAdd: () => _goTo(Routes.personPath()),
    );
  }
}
