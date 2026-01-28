import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_model.dart';
import 'package:app_conectados/repository/places_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ListPlace extends StatefulWidget {
  const ListPlace({super.key});

  @override
  State<ListPlace> createState() => _ListPlaceState();
}

class _ListPlaceState extends State<ListPlace> {
  List<Map>? filteredPlaces;
  bool _isLoading = true;

  final PlacesRepository repository = getIt.get();

  Future<void> _selectPlaces() async {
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
          "Erro ao carregar os locais",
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

  void _onDeletePlace(String idPlace) async {
    final bool confirmed = await CustomPopupAlert.yesOrNo(
      context: context,
      title: "Confirmar exclusão",
      content: "Tem certeza que deseja deletar este local?",
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await repository.delete(idPlace);
      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Local deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;

      if (e.code == '23503') {
        CustomPopupAlert.snackBar(
          "Não é possível deletar este local, pois ele está associado a um chamado.",
          backgroundColor: Colors.red,
          context: context,
        );
      } else {
        CustomPopupAlert.snackBar(
          "Erro ao deletar o local",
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
        filteredPlaces = null;
      });
      return;
    }
    setState(() {
      filteredPlaces = repository.places.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _goTo(String route) => context.go(route);

  @override
  void initState() {
    super.initState();
    _selectPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return ListModel(
      listNotifier: repository,
      title: "Lugares",
      isLoading: _isLoading,
      list: repository.places,
      onAdd: () => _goTo(Routes.placePath()),
      onDelete: (id) => _onDeletePlace(id),
      onSearch: (value) => _onSearch(value),
      onEdit: (id) => _goTo(Routes.placePath(id)),
      emptyMessage: "Nenhum local ativo encontrado.",
      filteredList: filteredPlaces,
    );
  }
}
