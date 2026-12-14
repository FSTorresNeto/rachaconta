# RachaConta Pro (Flutter)

Aplicativo mobile moderno em Flutter (Material Design 3) para organização e divisão justa de contas de restaurante.

## Funcionalidades

- **Divisão Fracionada por Item**: Marque exatamente quais pessoas consumiram cada item (ex: Pizza dividida para 5 de 10 pessoas, Suco dividido para 2 pessoas).
- **Taxa de Serviço Compartilhada**: Calcula os 10% (ou percentual customizável de 0% a 20%) sobre a conta e divide o valor igualmente entre todas as pessoas, inclusive quem não consumiu itens.
- **Resumo Individual Detalhado**: Mostra a fração consumida por cada pessoa (`1/5`, `1/2`, `1/10`) e o valor da taxa.
- **Exportação para WhatsApp**: Copia o fechamento formatado para a área de transferência com um toque.

Para regenerar os ícones e as telas de abertura após alterar as imagens, execute:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Como executar

1. Certifique-se de ter o SDK do Flutter instalado (`flutter doctor`).
2. Na pasta raiz do projeto (`rachaconta`), execute:
   ```bash
   flutter pub get
   flutter run
   ```

## Arquitetura

O projeto usa uma organização simples por funcionalidade:

```text
lib/
├── app/                         # MaterialApp e tema
├── core/formatters/             # Formatação reutilizável
├── features/split_bill/
│   ├── data/                    # Cenário de demonstração
│   ├── domain/                  # Modelos e cálculos puros
│   └── presentation/            # Tela e interação com o usuário
└── main.dart                    # Ponto de entrada
```

As regras de divisão ficam em `BillCalculator`, sem dependência da tela. Isso
permite testar os cálculos rapidamente e trocar a interface ou a fonte de dados
sem reescrever as regras financeiras.

Para validar o projeto:

```bash
flutter analyze
flutter test
```
