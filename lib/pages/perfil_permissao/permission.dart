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

class Permission extends StatefulWidget {
  const Permission({super.key, this.idProfile});

  final String? idProfile;

  @override
  State<Permission> createState() => _PermissionState();
}

class _PermissionState extends State<Permission> {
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
              content: Text("Erro ao carregar o perfil"),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopView(context);
        } else {
          return _buildMobileView(context);
        }
      },
    );
  }

  Widget _buildMobileView(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = repository.name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Adicionar Permissão"),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: Column(
        // spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          CustomTextInput(controller: repository.name, label: "Nome"),
          const SizedBox(height: 8),
          const Text("Selecione as permissões abaixo:"),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: repository.listPermissions.length,
              separatorBuilder: (context, index) => const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(),
              ),
              itemBuilder: (context, index) {
                Map item = repository.listPermissions[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: ChamadoModel(
                    hasBorder: false,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    backgroudColor: const Color(0x27002AFF),
                    child: SizedBox(
                      height: 50,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: ListTile(
                                title: Text(
                                  getValueOrDefault(item["nome"].toString()),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Color(0xAE002AFF),
                                    fontWeight: FontWeight.bold,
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
        margin: const EdgeInsets.only(bottom: 16),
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

  Widget _buildDesktopView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Adicionar Permissão"),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(32),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextInput(
                    controller: repository.name,
                    label: "Nome",
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Selecione as permissões abaixo:",
                    style: TextStyle(fontSize: 16),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.separated(
                      itemCount: repository.listPermissions.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        Map item = repository.listPermissions[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              getValueOrDefault(item["nome"].toString()),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Color(0xAE002AFF),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            value: item["selecionado"],
                            onChanged: (value) => setState(() {
                              item["selecionado"] = value!;
                            }),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 200,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _add(repository.name.text),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          backgroundColor: Colors.white.withOpacityValue(0.7),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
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
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF2148C0),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
