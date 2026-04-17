import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/people_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';

import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_switch_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Person extends StatefulWidget {
  const Person({super.key, this.idPerson, required this.perfil});

  final String? idPerson;
  final String perfil;

  @override
  State<Person> createState() => _PersonState();
}

class _PersonState extends State<Person> {
  bool isLoading = false;
  bool hidePass = true;
  final formKey = GlobalKey<FormState>();
  final TextEditingController password = .new();

  final PeopleRepository repository = getIt.get();

  bool _hasChanges = false;

  Future<void> _select() async {
    if (widget.idPerson == "Nova Pessoa") return;
    try {
      await repository.selectId(widget.idPerson!);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro ao carregar o pessoa: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _select();
  }

  @override
  void dispose() {
    super.dispose();
    repository.name.clear();
    repository.email.clear();
    repository.groupPermission = null;
    repository.status.clear();
  }

  Future<void> _update(String? name) async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      isLoading = true;
    });
    try {
      await repository.update(widget.idPerson!);
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Pessoa salva com sucesso!",
        backgroundColor: Colors.green,
        context: context,
      );
      context.go(Routes.peoplePath());
    } on PostgrestException {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Erro ao salvar pessoa",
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
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _insert() async {
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {} on AuthException catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        e.message,
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
    } catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado. Tente novamente.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        context.go(Routes.home);
        CustomPopupAlert.snackBar(
          "Usuário cadastrado com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
      }
    }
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
      if (widget.perfil == 'true') {
        context.go(Routes.config);
      } else {
        context.go(Routes.peoplePath());
      }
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
                  onPressed: () async {
                    if (_hasChanges) {
                      final confirm = await _showExitConfirmationDialog();
                      if (!confirm) return;
                    }
                    if (context.mounted) {
                      if (widget.perfil == 'true') {
                        context.go(Routes.config);
                      } else {
                        context.go(Routes.peoplePath());
                      }
                    }
                  },
                ),
                const Text(
                  "Pessoa",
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
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Nome é obrigatório";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextInput(
                      readOnly: widget.idPerson != "Nova Pessoa",
                      controller: repository.email,
                      label: "Email",
                      padding: EdgeInsets.zero,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Email é obrigatório";
                        }
                        if (!value.contains("@")) {
                          return "Email inválido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Text('Permissões', style: TextStyle(fontSize: 16)),
                    ),
                    CustomSelectorInput(
                      padding: EdgeInsets.zero,
                      enabled: AuthProvider.instance.hasPermission(1004),
                      value: repository.groupPermission,
                      hint: const Text("Selecione uma permissão"),
                      isExpanded: true,
                      items: repository.listGroupPermissions.map((Map option) {
                        return DropdownMenuItem<String>(
                          value: option["id"],
                          child: Text(option["nome"]),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          repository.groupPermission = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Text('Status', style: TextStyle(fontSize: 16)),
                    ),
                    CustomSwitchInput(
                      toolTip:
                          widget.idPerson == AuthProvider.instance.userId.text
                          ? "Você não pode alterar o status de si mesmo"
                          : null,
                      padding: EdgeInsets.zero,
                      value: repository.status.text == "A",
                      enabled:
                          (AuthProvider.instance.hasPermission(1004) &&
                          widget.idPerson !=
                              AuthProvider.instance.userId.text &&
                          widget.idPerson != "Nova Pessoa"),
                      onChanged: (value) {
                        setState(() {
                          repository.status.text = value ? "A" : "I";
                        });
                      },
                    ),
                    if (widget.idPerson == "Nova Pessoa") ...[
                      const SizedBox(height: 16),
                      CustomTextInput(
                        controller: password,
                        label: "Senha",
                        padding: EdgeInsets.zero,
                        obscureText: hidePass,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Senha é obrigatória";
                          }
                          return null;
                        },
                        icon: IconButton(
                          icon: Icon(
                            hidePass ? Icons.visibility : Icons.visibility_off,
                            color: Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePass = !hidePass;
                            });
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : widget.idPerson == "Nova Pessoa"
                            ? () => _insert()
                            : () => _update(repository.name.text),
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
                  onPressed: () async {
                    if (_hasChanges) {
                      final confirm = await _showExitConfirmationDialog();
                      if (!confirm) return;
                    }

                    if (context.mounted) {
                      if (widget.perfil == 'true') {
                        context.go(Routes.config);
                      } else {
                        context.go(Routes.peoplePath());
                      }
                    }
                  },
                ),
                const Text(
                  "Pessoa",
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
                Row(
                  children: [
                    Expanded(
                      child: CustomTextInput(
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
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: CustomTextInput(
                        readOnly: widget.idPerson != "Nova Pessoa",
                        controller: repository.email,
                        label: "Email",
                        padding: EdgeInsets.zero,
                        onChanged: (value) => _hasChanges = true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Email é obrigatório";
                          }
                          if (!value.contains("@")) {
                            return "Email inválido";
                          }

                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 8, bottom: 8),
                            child: Text(
                              'Permissões',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          CustomSelectorInput(
                            padding: EdgeInsets.zero,
                            enabled: AuthProvider.instance.hasPermission(1004),
                            value: repository.groupPermission,
                            hint: const Text("Selecione uma permissão"),
                            isExpanded: true,
                            items: repository.listGroupPermissions.map((
                              Map option,
                            ) {
                              return DropdownMenuItem<String>(
                                value: option["id"],
                                child: Text(option["nome"]),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                repository.groupPermission = value!;
                                _hasChanges = true;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 8, bottom: 8),
                            child: Text(
                              'Status',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          CustomSwitchInput(
                            toolTip:
                                widget.idPerson ==
                                    AuthProvider.instance.userId.text
                                ? "Você não pode alterar o status de si mesmo"
                                : null,
                            padding: EdgeInsets.zero,
                            value:
                                repository.status.text == "A" ||
                                widget.idPerson == "Nova Pessoa",
                            enabled:
                                (AuthProvider.instance.hasPermission(1004) &&
                                widget.idPerson !=
                                    AuthProvider.instance.userId.text &&
                                widget.idPerson != "Nova Pessoa"),
                            onChanged: (value) {
                              setState(() {
                                repository.status.text = value ? "A" : "I";
                                _hasChanges = true;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (widget.idPerson == "Nova Pessoa") ...[
                  const SizedBox(height: 32),
                  CustomTextInput(
                    controller: password,
                    label: "Senha",
                    padding: EdgeInsets.zero,
                    obscureText: hidePass,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Senha é obrigatória";
                      }
                      return null;
                    },
                    icon: IconButton(
                      icon: Icon(
                        hidePass ? Icons.visibility : Icons.visibility_off,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePass = !hidePass;
                        });
                        _hasChanges = true;
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 200,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : widget.idPerson == "Nova Pessoa"
                          ? () => _insert()
                          : () => _update(repository.name.text),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: const Color(0xFF002AFF),
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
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
