import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/repository/permissions_repository.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key, this.idProfile});

  final String? idProfile;

  @override
  State<PermissionPage> createState() => _Persontate();
}

class _Persontate extends State<PermissionPage> {
  bool isLoading = false;
  bool _isNew = false;

  final PermissionsRepository repository = getIt.get();

  Future<void> _add(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    if (_isNew) {
      try {
        Map id = await repository.add(name!);
        await repository.addPermissions(
          id["id"].toString(),
          repository.listPermissions
              .where((item) => item["selecionado"] == true)
              .map<String>((item) => item["id"].toString())
              .toList(),
        );
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Perfil salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.permissionsPath());
      } on PostgrestException catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Erro ao salvar: ${e.message}",
          backgroundColor: Colors.red,
          context: context,
        );
      } catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Ocorreu um erro inesperado: ${e.toString()}",
          backgroundColor: Colors.red,
          context: context,
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } else {
      try {
        await repository.update(widget.idProfile!, name!);
        await repository.updatePermissions(
          widget.idProfile!,
          repository.listPermissions
              .where((item) => item["selecionado"] == true)
              .map<String>((item) => item["id"].toString())
              .toList(),
        );
        setState(() {
          isLoading = false;
        });
        if (!mounted) return;
        context.go(Routes.permissionsPath());
      } on PostgrestException catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Erro ao salvar: ${e.message}",
          backgroundColor: Colors.red,
          context: context,
        );
      } catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Ocorreu um erro inesperado: ${e.toString()}",
          backgroundColor: Colors.red,
          context: context,
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _select() async {
    if (_isNew) {
      try {
        await repository.selectNewPermissions();
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erro ao carregar as permissões"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      try {
        await repository.selectId(widget.idProfile!);
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erro ao carregar o pessoa"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _isNew = widget.idProfile == "Novo Perfil";
    _select();
  }

  @override
  void dispose() {
    super.dispose();
    repository.name.clear();
    repository.listPermissions = [];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = repository.name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;
    return Scaffold(
      appBar: AppBar(
        title: Text("Adicionar Permissão"),
        backgroundColor: Color(0x27002AFF),
      ),
      body: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextInput(controller: repository.name, label: "Nome"),
          Text("Selecione as permissões abaixo:"),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: const Divider(),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: repository.listPermissions.length,
              separatorBuilder: (context, index) => Padding(
                padding: const .symmetric(horizontal: 16),
                child: const Divider(),
              ),
              itemBuilder: (context, index) {
                Map item = repository.listPermissions[index];

                return Padding(
                  padding: const .symmetric(horizontal: 32),
                  child: ChamadoModel(
                    hasBorder: false,
                    borderRadius: .all(.circular(16)),
                    backgroudColor: Color(0x27002AFF),
                    child: SizedBox(
                      height: 50,
                      child: Padding(
                        padding: const .symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: .center,
                          children: [
                            Expanded(
                              child: ListTile(
                                title: Text(
                                  getValueOrDefault(item["nome"].toString()),
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Color(0xAE002AFF),
                                    fontWeight: .bold,
                                  ),
                                ),
                                trailing: Checkbox(
                                  value: item["selecionado"],
                                  onChanged: (value) => setState(() {
                                    item["selecionado"] = value!;
                                  }),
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
            ),
          ),
        ],
      ),
      bottomSheet: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        width: buttonWidth,
        height: 48,
        child: ElevatedButton(
          onPressed: isLoading ? null : () => _add(repository.name.text),
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            backgroundColor: Colors.white.withOpacityValue(0.7),
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : const Text(
                  "Gravar",
                  style: TextStyle(fontSize: 16, color: Color(0xFF2148C0)),
                ),
        ),
      ),
    );
  }
}
