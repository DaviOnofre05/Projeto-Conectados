# Projeto Conectados

O **Projeto Conectados** é uma plataforma completa desenvolvida em Flutter para o **gerenciamento de ocorrências e chamados**. O sistema facilita a comunicação e a resolução de problemas em condomínios, empresas ou instituições, permitindo que usuários registrem incidentes com detalhes, fotos e níveis de urgência.

## 📱 Funcionalidades Principais

O aplicativo oferece um conjunto robusto de recursos para administradores e usuários:

*   **Gestão de Chamados**:
    *   **Abertura de Chamados**: Registro rápido de ocorrências com descrição, local, nível de urgência e foto.
    *   **Acompanhamento**: Status visual dos chamados (Aberto, Em andamento, Resolvido).
    *   **Histórico**: Visualização completa de chamados anteriores.
*   **Controle de Acesso e Usuários**:
    *   **Autenticação**: Login e Cadastro seguros de usuários.
    *   **Perfis**: Gerenciamento de pessoas e suas permissões no sistema.
*   **Administração**:
    *   **Lugares**: Cadastro e gestão dos locais onde as ocorrências podem ser registradas.
    *   **Níveis de Urgência**: Configuração de prioridades (ex: Baixa, Média, Alta) com cores personalizadas.
*   **Interface Intuitiva**: Design moderno e fácil de usar, focado na experiência do usuário.

---

## 🛠️ Documentação Técnica (Para Desenvolvedores)

Este projeto foi construído utilizando **Flutter** com **Supabase** como backend.

### Estrutura do Projeto

*   **`lib/`**: Código fonte principal.
    *   **`main.dart`**: Ponto de entrada.
    *   **`config.dart`**: Configurações globais.
    *   **`models/`**: Classes de dados (ex: `ChamadoModel`, `LoginModel`).
    *   **`pages/`**: Telas do aplicativo (Auth, Home, Gestão, Configurações).
    *   **`repository/`**: Camada de acesso a dados (Supabase).
    *   **`widgets/`**: Componentes de UI reutilizáveis.
    *   **`util/`**: Utilitários (Providers, Formatadores).

### Tecnologias Utilizadas

*   **Frontend**: Flutter (Dart)
*   **Backend/Banco de Dados**: Supabase
*   **Gerenciamento de Estado**: Provider
*   **Roteamento**: go_router

### Como Rodar o Projeto

#### Pré-requisitos
*   [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado.
*   Acesso configurado ao projeto no Supabase (variáveis de ambiente).

#### Passo a Passo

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
