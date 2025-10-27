import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/people_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PersonPage extends StatefulWidget {
  const PersonPage({super.key, this.idPerson, required this.perfil});

  final String? idPerson;
  final String perfil;

  @override
  State<PersonPage> createState() => _Persontate();
}

class _Persontate extends State<PersonPage> {
  bool isLoading = false;

  final PeopleRepository repository = getIt.get();

  Future<void> _select() async {
    if (widget.idPerson?.isEmpty ?? true) return;
    try {
      debugPrint("Entrou no select");
      await repository.selectId(widget.idPerson!);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro ao carregar o pessoa: e"),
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
      await repository.update(widget.idPerson!, name!);
      setState(() {
        isLoading = false;
      });
      if (!mounted) return;
      context.go(Routes.peoplePath());
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = repository.name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;

    return Scaffold(
      appBar: AppBar(
        title: Text("Pessoa"),
        backgroundColor: Color(0x27002AFF),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.perfil == 'true') {
              context.go(Routes.config);
            } else {
              context.go(Routes.peoplePath());
            }
          },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextInput(
            cursorColor: Colors.black,
            hasBorder: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            labelStyle: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: const TextStyle(color: Colors.black),
            controller: repository.name,
            label: "Nome",
            style: const TextStyle(color: Colors.black),
          ),
          CustomTextInput(
            readOnly: true,
            cursorColor: Colors.black,
            hasBorder: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            labelStyle: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: const TextStyle(color: Colors.black),
            controller: repository.email,
            label: "Email",
            style: const TextStyle(color: Colors.black),
          ),
          Text('Permissões', textAlign: TextAlign.start),
          CustomSelectorInput(
            enabled: AuthProvider.instance.hasPermission(1004),
            borderRadius: BorderRadius.all(Radius.circular(16)),
            underline: SizedBox(),
            padding: EdgeInsets.all(8),
            value: repository.groupPermission,
            hint: Text("Selecione uma permissão"),
            isExpanded: true,
            items: repository.listGroupPermissions.map((
              Map<String, dynamic> option,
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: buttonWidth,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _update(repository.name.text),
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
        ],
      ),
    );
  }
}
