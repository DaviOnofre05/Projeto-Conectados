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

  final PeopleRepository repository = getIt.get();

  Future<void> _select() async {
    if (widget.idPerson?.isEmpty ?? true) return;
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
    repository.listGroupPermissions = [];
  }

  Future<void> _update(String? name) async {
    if (name?.isEmpty ?? true) return;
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
                  onPressed: () {
                    if (widget.perfil == 'true') {
                      context.go(Routes.config);
                    } else {
                      context.go(Routes.peoplePath());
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
                    ),
                    const SizedBox(height: 16),
                    CustomTextInput(
                      readOnly: true,
                      controller: repository.email,
                      label: "Email",
                      padding: EdgeInsets.zero,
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
                          widget.idPerson != AuthProvider.instance.userId.text),
                      onChanged: (value) {
                        setState(() {
                          repository.status.text = value ? "A" : "I";
                        });
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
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
                  onPressed: () {
                    if (widget.perfil == 'true') {
                      context.go(Routes.config);
                    } else {
                      context.go(Routes.peoplePath());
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
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: CustomTextInput(
                        readOnly: true,
                        controller: repository.email,
                        label: "Email",
                        padding: EdgeInsets.zero,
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
                            value: repository.status.text == "A",
                            enabled:
                                (AuthProvider.instance.hasPermission(1004) &&
                                widget.idPerson !=
                                    AuthProvider.instance.userId.text),
                            onChanged: (value) {
                              setState(() {
                                repository.status.text = value ? "A" : "I";
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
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
