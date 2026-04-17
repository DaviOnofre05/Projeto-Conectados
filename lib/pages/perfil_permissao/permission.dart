import 'package:app_conectados/config.dart';

import 'package:app_conectados/repository/permissions_repository.dart';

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

  final formKey = GlobalKey<FormState>();
  bool _hasChanges = false;

  Future<void> _add(String? name) async {
    if (!formKey.currentState!.validate()) return;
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

  Future<bool> _showExitConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text(
          'Você fez alterações que não foram salvas. Deseja realmente sair?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sair sem salvar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleBackNavigation() async {
    if (_hasChanges) {
      final confirm = await _showExitConfirmationDialog();
      if (!confirm) return;
    }
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackNavigation();
      },
      child: Form(
        key: formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 800) {
              return _buildDesktopView(context);
            } else {
              return _buildMobileView(context);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMobileView(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        toolbarHeight: 120,
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _handleBackNavigation,
                ),
                const Text(
                  "Adicionar Permissão",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextInput(
                      controller: repository.name,
                      label: "Nome",
                      padding: EdgeInsets.zero,
                      onChanged: (value) => _hasChanges = true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Nome é obrigatório";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Selecione as permissões abaixo:",
                      style: TextStyle(fontSize: 16),
                    ),
                    const Divider(height: 32),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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
                              _hasChanges = true;
                            }),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _add(repository.name.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF002AFF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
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
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopView(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        toolbarHeight: 120,
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _handleBackNavigation,
                ),
                const Text(
                  "Adicionar Permissão",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(32),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextInput(
                  controller: repository.name,
                  label: "Nome",
                  padding: EdgeInsets.zero,
                  onChanged: (value) => _hasChanges = true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Nome é obrigatório";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  "Selecione as permissões abaixo:",
                  style: TextStyle(fontSize: 16),
                ),
                const Divider(height: 32),
                Flexible(
                  fit: FlexFit.loose,
                  child: ListView.separated(
                    shrinkWrap: true,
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
                            _hasChanges = true;
                          }),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 200,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () => _add(repository.name.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF002AFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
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
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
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
    );
  }
}
