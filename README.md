# AWS Terraform Deployment Template
Dieses Projekt dient als Vorlage um zukünftig über die Github Template Funktion ein standardisiertes Projekt, inklusive CI/CD Pipeline, für ein Terraform Deployment in AWS aufzubauen.

Für das Deployment werden Github-Actions verwendet und die Authentifzierung erfolgt per OIDC und spezifischen Rollen im AWS-Zielaccount. Die tf.state Dateien müssen in einem externen Backend gespeichert und verwaltet werden. Das Template-Projekt ermöglicht die Unterscheidung und das Management einer DEV- und PROD-Umgebung, basierend auf der Verwendung von dev- und main-Branch und den zugehörigen Environments (production & development) in Github.

## CI/CD Overview
![github-tf-workflow](https://github.com/user-attachments/assets/b355721b-1b4e-4c4b-9f3c-5b68073ed540)

## Setup & Requirements

### Configure Github OIDC in AWS
- Hier kann die ausführliche Dokumentation von Github eingesehen werden: https://docs.github.com/en/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services
- Und hier die Dokumentation von AWS: https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html

Zuerst muss in AWS ein OIDC Provider angelegt werden. Dazu folgende Angaben verwenden:
>To add the GitHub OIDC provider to IAM, see the AWS documentation.
>  - For the provider URL: Use https://token.actions.githubusercontent.com
>  - For the "Audience": Use sts.amazonaws.com if you are using the official action.

Nun muss mindestens eine AWS Rolle (wahlweise eine pro Environment) angelegt werden und die **ARN später dem Projekt als Secret bereitgestellt werden**. Die Berechtigungen sollten dabei nach Least Privilege den im Projekt genutzten Services und Ressourcen angepasst werden. Außerdem benötigt die AWS Rolle Zugriff auf S3-Bucket und Dynamo-DB für die Verwaltung der tf.states im Backend. Dazu sollte eine [customer-managed Policy](templates/terraform-backend-access-policy.json) an die Rolle angehängt werden.

Als Trust Policy kann [diese](templates/aws-trust-policy-template.json) JSON Vorlage verwendet werden. Sie ermöglicht die Nutzung der Github Environments und beschränkt welches Environment (in aussschlielich dem definierten Projekt) die Rolle assumen darf. Hier kan man auch noch weitere Einschränkungen wie bspw. den spezifischen Branch bei Bedarf hinzufügen.

### Initial Project Configuration
Nachdem die Vorlage kopiert wurde müssen folgende Einstellungen einmalig in den globalen Projekt-Einstellungen vorgenommen werden.

#### Project Environments & Secrets
Für die Bereitstellung mehrerer Deployments in AWS verwendet dieses Projekt Project Environments und Secrets. Diese müssen einmalig auf Projektebene pro Github Environment konfiguriert werden. Im Standard existieren die Environments Production & Development mit den folgenden ENV-Variablen und Secrets. Diese können im Umfang beliebig an die eigenen Anforderungen angepasst werden.
ENV-Variablen:
- AWS_REGION
- ENVIRONMENT (für Resource-Naming in AWS)

Secrets:
- AWS_ROLE_ARN

#### Main-Branch/Production Protection
Um das direkte Deployment in den Main-Branch und damit die Produktivumgebung zu verhinden besteht ein sogenanntes Ruleset. [Diese](templates/protect-main-branch.json) Konfiguration wurde beispielhaft für dieses Template Repository verwendet.

### Terraform Destroy Workflow Authorization
Innerhalb des Templates besteht ein Github Actions Workflow mit dem manuell die aktuell angelegten AWS-Ressourcen zu einer Umgebung gelöscht werden könnenn (terraform destroy). Damit dies nicht durch alle vorgenommen werden kann müssen authorisierte Benutzer explizit in der Konfiguration hinterlegt werden. Dazu [hier](.github/workflows/resource-deletion.yml) den folgenden Part bearbeiten und die Github Benutzernamen eintragen. Beispielsweise:
`if: contains('["user-dummy-a","user-dummy-b"]', github.actor)`

### Terraform Backend
Im Terraform [Konfiguration-File](terraform/prod/terraform.tf) (PROD) und [Konfiguration-File](terraform/dev/terraform.tf) (DEV) muss separat für jede Umgebung die AWS Backend Konfiguration angegeben werden. Dabei unbedingt darauf achten, dass sich die tf.state Dateien zwischen PROD und DEV unterscheiden und sich nicht gegenseitig überschreiben.
