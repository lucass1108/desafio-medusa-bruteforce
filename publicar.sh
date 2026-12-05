#!/bin/bash
# Script para publicar o desafio DIO (Medusa + Kali Linux) no GitHub.
# Uso: ./publicar.sh SEU_USUARIO_GITHUB NOME_DO_REPOSITORIO
#
# Pré-requisitos:
# - git instalado e autenticado (gh auth login, ou token configurado)
# - pasta atual contendo este script junto com README.md, images/ e wordlists/

set -e

USUARIO="$1"
REPO="$2"

if [ -z "$USUARIO" ] || [ -z "$REPO" ]; then
  echo "Uso: ./publicar.sh SEU_USUARIO_GITHUB NOME_DO_REPOSITORIO"
  exit 1
fi

echo "Verificando arquivos necessários..."
for f in README.md images wordlists; do
  if [ ! -e "$f" ]; then
    echo "ERRO: '$f' não encontrado na pasta atual. Coloque todos os arquivos na mesma pasta deste script."
    exit 1
  fi
done

echo "Criando repositório remoto (se ainda não existir)..."
if command -v gh &> /dev/null; then
  gh repo create "$REPO" --public --source=. --remote=origin 2>/dev/null || echo "Repositório já existe ou gh não autenticado — ajuste manualmente se necessário."
else
  echo "AVISO: GitHub CLI (gh) não encontrado. Crie o repositório manualmente em https://github.com/new antes de continuar, com o nome: $REPO"
fi

echo "Inicializando repositório git local..."
git init -q
git add README.md images wordlists
git commit -m "Desafio DIO - Forca bruta com Medusa e Kali Linux" -q || echo "Nada novo para commitar."
git branch -M main

if ! git remote | grep -q origin; then
  git remote add origin "https://github.com/${USUARIO}/${REPO}.git"
fi

echo "Enviando para o GitHub..."
git push -u origin main

echo "Concluído! Repositório disponível em: https://github.com/${USUARIO}/${REPO}"
