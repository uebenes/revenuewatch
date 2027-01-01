---
title: "Política de privacidade"
description: "Como o RevenueWatch e este site tratam dados – sem backend próprio, os dados de receita ficam no seu dispositivo e anúncios apenas na versão gratuita."
---

## 1. Controlador

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Alemanha\
E-mail: [info@smartdeer.org](mailto:info@smartdeer.org)

Esta política de privacidade se aplica ao app RevenueWatch para iOS e Android ("app") e aos sites revenuewatch.smartdeer.de e revenuewatch.smartdeer.org ("site").

## 2. Resumo

- O RevenueWatch **não tem backend próprio**. Seus dados de receita do RevenueCat e do AdMob são transferidos diretamente entre o seu dispositivo e o respectivo provedor e armazenados apenas no seu dispositivo. Nós não os recebemos.
- Suas credenciais (chave secreta do RevenueCat, login do Google) ficam apenas no armazenamento seguro do seu dispositivo.
- A **versão gratuita** exibe anúncios por meio do Google AdMob. Anúncios personalizados e rastreamento só ocorrem com o seu consentimento. Com o **Premium**, o app não carrega nenhum SDK de anúncios.
- Gerenciamos a compra do Premium pelo RevenueCat com um identificador anônimo.
- O site não usa cookies nem rastreamento.

## 3. Tratamento de dados no app

### 3.1 Conexão com o RevenueCat

Ao conectar um projeto do RevenueCat, você informa uma chave secreta (somente leitura) e o ID do projeto. O app os usa para buscar métricas e transações do seu projeto diretamente pela API do RevenueCat. Os dados são transferidos exclusivamente para a RevenueCat, Inc. Para esse tratamento, o RevenueCat é a sua parte contratual; aplicam-se os termos da sua conta do RevenueCat. Para a visão de clientes, o app também busca as assinaturas e os eventos de assinatura (por exemplo, cancelamento, expiração, problema de pagamento) dos seus clientes pagantes. Para isso, ele trata o ID do cliente (`app_user_id`) que o seu app atribui no RevenueCat; endereços de e-mail e atributos de assinante não são armazenados. Quando você abre um cliente no app, ele também busca quando esse cliente abriu o seu app pela última vez, em que país, com qual versão do app e em qual plataforma (com a versão do sistema). Nenhuma localização mais precisa que o país é buscada.

Você pode conectar vários projetos do RevenueCat, cada um com sua própria chave secreta. Cada chave é usada somente para consultas do respectivo projeto. Se você remover um projeto, o app exclui do seu dispositivo a chave, o ícone e os dados dele.

O app carrega o ícone de um projeto do endereço de internet informado pelo RevenueCat, incluindo eventuais redirecionamentos (por exemplo, para um servidor da Apple), e o armazena no seu dispositivo. Por motivos técnicos, os operadores desses servidores recebem o seu endereço IP. Chaves secretas, dados de receita ou dados de clientes não são transmitidos nesse processo.

### 3.2 Conexão com o AdMob

Ao conectar uma conta do AdMob, você faz login com o Google e concede ao app acesso somente leitura (`admob.readonly`). O app o usa para buscar os relatórios da sua conta do AdMob diretamente pela API do AdMob. O login e todas as solicitações ocorrem exclusivamente entre o seu dispositivo e o Google. Você pode desconectar a conta no app ou revogar o acesso na sua conta do Google a qualquer momento.

### 3.3 Armazenamento local

O app armazena métricas, relatórios, transações e configurações em um banco de dados no seu dispositivo para que fiquem disponíveis off-line. Isso inclui uma base de clientes com o ID do cliente (`app_user_id`), as assinaturas e os eventos de assinatura dos seus clientes pagantes. Para os clientes cujo detalhe você abriu, ela contém também a data e hora, o país, a versão do app e a plataforma (com a versão do sistema) da última abertura do seu app. Ela não sai do dispositivo; somente se você escolher "Abrir no RevenueCat" no detalhe do cliente, o navegador abre o painel do RevenueCat com o ID do cliente no endereço. A base de clientes é excluída ao desconectar o RevenueCat, com "Excluir todos os dados locais" ou ao desinstalar o app. As credenciais ficam no Keychain do iOS ou no Android Keystore e são excluídas dos backups do dispositivo. "Excluir todos os dados locais" nas configurações, ou a desinstalação do app, remove todos esses dados. O bloqueio opcional do app usa a biometria ou o código do seu dispositivo; não recebemos nenhum dado disso.

A base legal para oferecer essas funções é a execução do contrato de uso (art. 6º, n.º 1, alínea b do RGPD). Como os dados só saem do seu dispositivo em direção ao respectivo provedor, a SmartDeer GmbH não trata nenhum dos seus dados de receita nem das suas credenciais.

### 3.4 Anúncios na versão gratuita (Google AdMob)

A versão gratuita exibe um banner de anúncio. Para isso usamos o Google Mobile Ads SDK da Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Irlanda ("Google").

- **Consentimento:** antes do primeiro anúncio, o app solicita o seu consentimento pela User Messaging Platform (UMP) do Google (no EEE, no Reino Unido e na Suíça). No iOS, o app pergunta também pelo App Tracking Transparency (ATT) se o identificador de publicidade (IDFA) pode ser usado. Você pode alterar sua escolha a qualquer momento nas configurações, em "Opções de privacidade de anúncios", ou nos ajustes do iOS.
- **Dados tratados:** endereço IP (e uma localização aproximada derivada dele), informações do dispositivo e do app, interações com anúncios, dados de diagnóstico do SDK e – somente com o seu consentimento – o ID de publicidade do seu dispositivo (IDFA ou ID de publicidade do Google).
- **Finalidades:** exibir e medir anúncios, anúncios personalizados com consentimento, prevenção de fraude e abuso.
- **Bases legais:** seu consentimento para o acesso a informações no seu dispositivo e para anúncios personalizados (§ 25, n.º 1 TDDDG, art. 6º, n.º 1, alínea a do RGPD). Sem consentimento, o Google pode exibir anúncios não personalizados ou limitados; o tratamento tecnicamente necessário para isso se baseia no nosso legítimo interesse em financiar a versão gratuita com anúncios (art. 6º, n.º 1, alínea f do RGPD).
- Seus dados de receita, credenciais ou identificadores das suas próprias contas do RevenueCat e do AdMob **não** são repassados ao sistema de anúncios.

O Google trata parte dos dados sob sua própria responsabilidade. Mais informações: [policies.google.com/privacy](https://policies.google.com/privacy) e [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Compra do Premium (RevenueCat)

O Premium é uma compra única pela App Store ou pelo Google Play. Para gerenciar a compra usamos a RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, EUA, em um projeto próprio, separado do seu projeto do RevenueCat. São tratados um ID de usuário do app aleatório e anônimo, os recibos de compra da loja e dados técnicos como versão do app, sistema operacional e país da loja. Não recebemos seu nome nem seu endereço de e-mail. O pagamento em si é processado pela Apple ou pelo Google. A base legal é a execução do contrato (art. 6º, n.º 1, alínea b do RGPD). A RevenueCat atua como nossa operadora.

### 3.6 Feedback

Se você escolher "Enviar feedback" no app, seu app de e-mail é aberto com uma mensagem preparada contendo a versão do app, a plataforma e o idioma. Recebemos apenas o que você de fato envia e o usamos para atender à sua solicitação (art. 6º, n.º 1, alínea f do RGPD). Excluímos os e-mails depois de resolvidos, salvo obrigações de retenção.

## 4. Site

O site é hospedado pela IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Alemanha. A cada acesso a uma página, o servidor web trata automaticamente dados de conexão: endereço IP, data e hora, endereço acessado, volume de dados transferidos, código de status, referenciador e identificação do navegador. Isso é necessário para disponibilizar o site e mantê-lo seguro (art. 6º, n.º 1, alínea f do RGPD). A IONOS exclui ou anonimiza esses registros automaticamente após pouco tempo. A IONOS atua como nossa operadora.

O site não usa cookies nem serviços de análise ou rastreamento e não carrega conteúdo de terceiros. As fontes são servidas pelo nosso próprio servidor.

## 5. Transferências para países terceiros

O Google e o RevenueCat podem transferir dados para os EUA. A base é o EU-U.S. Data Privacy Framework, quando o respectivo provedor é certificado, e, caso contrário, as cláusulas contratuais padrão da Comissão Europeia (art. 46º, n.º 2, alínea c do RGPD).

## 6. Prazo de armazenamento

- Dados no app: até você desconectar, excluir os dados nas configurações ou desinstalar o app.
- Compra do Premium: enquanto a compra for válida e houver obrigações legais de retenção.
- Anúncios: conforme os prazos do Google; você pode revogar seu consentimento a qualquer momento.
- Registros do servidor do site: alguns dias na IONOS.

## 7. Seus direitos

Você tem direito de acesso (art. 15 do RGPD), retificação (art. 16 do RGPD), eliminação (art. 17 do RGPD), limitação do tratamento (art. 18 do RGPD) e portabilidade dos dados (art. 20 do RGPD). Você pode revogar um consentimento a qualquer momento com efeito para o futuro (art. 7º, n.º 3 do RGPD); no app, em "Opções de privacidade de anúncios".

Quando tratamos dados com base em legítimo interesse (art. 6º, n.º 1, alínea f do RGPD), você pode se opor a qualquer momento por motivos relacionados à sua situação particular (art. 21 do RGPD).

Para exercer seus direitos, basta enviar um e-mail para [info@smartdeer.org](mailto:info@smartdeer.org). Como não recebemos os dados do seu app, não podemos fornecer informações sobre eles; você pode consultá-los e excluí-los no app a qualquer momento.

Você também tem o direito de apresentar reclamação a uma autoridade de proteção de dados, por exemplo o Comissário Estadual de Proteção de Dados e Liberdade de Informação de Baden-Württemberg.

Não há tomada de decisão automatizada nos termos do art. 22 do RGPD. O app não se destina a menores de 16 anos.

## 8. Alterações

Atualizamos esta política de privacidade quando o app, o site ou a situação jurídica mudam. Vale a versão publicada aqui.
