import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_model.dart';
import 'package:app_conectados/repository/permissions_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ListPermissions extends StatefulWidget {
  const ListPermissions({super.key});

  @override
  State<ListPermissions> createState() => _ListPermissionsState();
}

class _ListPermissionsState extends State<ListPermissions> {
  List<Map>? filteredPermissions;
  bool _isLoading = true;

  final PermissionsRepository repository = getIt.get();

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

  Future<void> _onDeletePermission(String idPermission) async {
    final bool confirmed = await CustomPopupAlert.yesOrNo(
      context: context,
      title: "Confirmar exclusão",
      content: "Tem certeza que deseja deletar este nível?",
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await repository.delete(idPermission);
      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Nível deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
    } on PostgrestException {
      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Erro ao deletar o perfil",
        backgroundColor: Colors.red,
        context: context,
      );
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
        filteredPermissions = null;
      });
      return;
    }
    setState(() {
      filteredPermissions = repository.permissions.where((item) {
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
      title: "Perfil de Permissões",
      isLoading: _isLoading,
      list: repository.permissions,
      onAdd: () => _goTo(Routes.permissionPath()),
      onDelete: (id) => _onDeletePermission(id),
      onSearch: (value) => _onSearch(value),
      onEdit: (id) => _goTo(Routes.permissionPath(id)),
      emptyMessage: "Nenhum perfil encontrado.",
      filteredList: filteredPermissions,
    );
  }
}
