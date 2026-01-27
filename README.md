# Projeto Conectados

Um projeto Flutter projetado para gerenciar conexões, apresentando autenticação de usuários, gerenciamento de permissões e vários recursos (pessoas, lugares, níveis de urgência).

## Mapa do App

Este mapa descreve a estrutura do projeto para ajudar os desenvolvedores a navegar no código.

### `lib/`
A lógica principal e UI da aplicação.

*   **`main.dart`**: Ponto de entrada da aplicação.
*   **`config.dart`**: Configurações.

#### `models/`
Definições de dados e objetos de lógica de negócios.
*   `login_model.dart`, `register_model.dart`: Modelos de autenticação.
*   `chamado_model.dart`: Modelo de Chamado/Solicitação.
*   `forgot_password_model.dart`, `update_password_model.dart`: Gerenciamento de senha.
*   `list_option_items.dart`: Modelos para itens de lista.
*   `tabs.dart`: Definições de abas.

#### `pages/`
Telas e visualizações da aplicação.
*   **Auth**: `login_page.dart`, `register_page.dart`, `forgot_password_page.dart`, `update_password_page.dart`.
*   **Core**: `home_page.dart`, `splash_page.dart`.
*   **Gestão**: `people_page.dart`, `person_page.dart`, `places_page.dart`, `new_place_page.dart`.
*   **Configurações/Permissões**: `permission_page.dart`, `permissions_page.dart`, `config_page.dart`.
*   **Recursos**: `urgency_levels_page.dart`, `new_urgency_level_page.dart`, `item_page.dart`.

#### `repository/`
Camada de acesso a dados, provavelmente interagindo com o Supabase.
*   `chamado_repository.dart`: Operações de dados para chamados/solicitações.
*   `people_repository.dart`, `places_repository.dart`: Operações de dados para entidades.
*   `permissions_repository.dart`: Operações de dados para controle de acesso.
*   `urgency_levels_repository.dart`: Operações de dados para configurações de urgência.

#### `util/`
Classes auxiliares e lógica compartilhada.
*   `auth_provider.dart`: Gerenciamento de estado de autenticação.
*   `user_preferences.dart`: Armazenamento local/preferências.
*   `format_things.dart`: Utilitários de formatação.
*   `color_extensions.dart`: Auxiliares de manipulação de cores.

#### `widgets/`
Componentes de UI reutilizáveis.
*   **Navegação**: `nav_bar.dart`, `app_navigation.dart` (Configuração do roteador).
*   **Entradas**: `custom_text_input.dart`, `custom_selector_input.dart`, `custom_image_picker.dart`, `custom_date_picker.dart`.
*   **Exibição**: `chamados_list.dart`, `custom_popup_alert.dart`.

## Documentação do Desenvolvedor

### Pré-requisitos
-   [Flutter SDK](https://flutter.dev/docs/get-started/install) (versão ^3.10.0)
-   Dart SDK

### Começando

1.  **Clone o repositório:**
    ```bash
    git clone <url-do-repositorio>
    cd Projeto-Conectados
    ```

2.  **Instale as dependências:**
    ```bash
    flutter pub get
    ```

3.  **Execute a aplicação:**
    ```bash
    flutter run
    ```

### Arquitetura e Tecnologias Chave

*   **Gerenciamento de Estado**: Usa `Provider` (via `auth_provider.dart` e outros) ou padrões padrão de `StatefulWidget`.
*   **Roteamento**: Usa `go_router` para gerenciamento de navegação (`lib/widgets/app_navigation.dart`).
*   **Backend**: `supabase_flutter` sugere que o Supabase é usado como serviço de backend.
*   **Componentes de UI**: Widgets personalizados em `lib/widgets/` facilitam um design consistente.
*   **Fontes**: `google_fonts`.

### Guia da Estrutura de Diretórios
-   **`models`**: Objetos Dart simples representando linhas do banco de dados ou respostas da API.
-   **`pages`**: Widgets de tela cheia mapeados para rotas.
-   **`repository`**: Classes que lidam com chamadas de rede e transações de banco de dados. Isole a busca de dados aqui.
-   **`widgets`**: Widgets menores e reutilizáveis usados em várias páginas.
