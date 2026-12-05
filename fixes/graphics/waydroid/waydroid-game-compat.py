#!/usr/bin/python3
"""Reversible, GUI-launched Waydroid 1.6.3 compatibility test."""

from pathlib import Path
import os
import re
import shutil
import subprocess
import sys
import tempfile


HELPER = Path('/usr/local/libexec/waydroid-avatar-world-compat')
LXC_CONFIG = Path('/var/lib/waydroid/lxc/waydroid/config')
STATE = Path('/var/lib/galaxybook-lakefield/waydroid')
BACKUP = STATE / 'waydroid-avatar-world-compat.before-1.6.3-test'
OLD_RULE = "value='0' if version=='1.6.2' else '1'"
TEST_RULE = "value='0' if version in ('1.6.2','1.6.3') else '1'"
FLAG_RE = re.compile(r'(?m)^lxc\.no_new_privs\s*=\s*([01])\s*$')


def run(args):
    return subprocess.run(args, check=True, timeout=90)


def write_atomic(path, contents):
    st = path.stat()
    fd, name = tempfile.mkstemp(prefix='.waydroid-game-compat-', dir=path.parent)
    try:
        with os.fdopen(fd, 'w') as stream:
            stream.write(contents)
        os.chmod(name, st.st_mode & 0o777)
        os.chown(name, st.st_uid, st.st_gid)
        os.replace(name, path)
    finally:
        if os.path.exists(name):
            os.unlink(name)


def flag_value():
    matches = FLAG_RE.findall(LXC_CONFIG.read_text())
    if len(matches) != 1:
        raise RuntimeError('Não encontrei uma única configuração lxc.no_new_privs reconhecível.')
    return matches[0]


def restart_and_check(expected):
    run(['systemctl', 'restart', 'waydroid-container.service'])
    run(['systemctl', 'is-active', '--quiet', 'waydroid-container.service'])
    actual = flag_value()
    if actual != expected:
        raise RuntimeError(f'O contêiner voltou com lxc.no_new_privs={actual}; esperado {expected}.')


def apply_test():
    print('Aviso: lxc.no_new_privs=0 reduz uma proteção para todos os processos do contêiner Android.')
    version = subprocess.check_output(['/usr/bin/waydroid', '--version'], text=True).strip()
    if version != '1.6.3':
        raise RuntimeError(f'Teste preparado somente para Waydroid 1.6.3; detectado {version}.')
    run(['systemctl', 'is-active', '--quiet', 'waydroid-container.service'])
    STATE.mkdir(parents=True, exist_ok=True)
    current = HELPER.read_text()

    if TEST_RULE in current:
        if not BACKUP.is_file() or BACKUP.read_text().replace(OLD_RULE, TEST_RULE) != current:
            raise RuntimeError('A regra parece alterada, mas não há backup correspondente; nada foi reiniciado.')
        if flag_value() == '0':
            print('O teste já está aplicado: lxc.no_new_privs=0.')
            return
    elif current.count(OLD_RULE) == 1:
        if BACKUP.exists():
            if BACKUP.read_text() != current:
                raise RuntimeError(f'O backup existente não corresponde à regra atual: {BACKUP}')
        else:
            shutil.copy2(HELPER, BACKUP)
        write_atomic(HELPER, current.replace(OLD_RULE, TEST_RULE))
    else:
        raise RuntimeError('A regra local mudou; nenhum arquivo foi alterado.')

    try:
        restart_and_check('0')
    except Exception:
        if BACKUP.exists():
            write_atomic(HELPER, BACKUP.read_text())
            try:
                run(['systemctl', 'restart', 'waydroid-container.service'])
            except Exception:
                pass
        raise

    print('Teste aplicado: Waydroid 1.6.3 iniciou com lxc.no_new_privs=0.')
    print('O serviço Android foi reiniciado; dados e apps não foram apagados.')
    print(f'Backup da regra anterior: {BACKUP}')
    print('Reabra a sessão Waydroid e teste o jogo. Use a ação restore para reverter a alteração.')


def restore_test():
    if not BACKUP.is_file():
        raise RuntimeError(f'Backup de reversão não encontrado: {BACKUP}')
    current = HELPER.read_text()
    original = BACKUP.read_text()
    expected_test = original.replace(OLD_RULE, TEST_RULE)
    if current == original:
        restart_and_check('1')
        print('A regra original já está restaurada: lxc.no_new_privs=1.')
        return
    if original.count(OLD_RULE) != 1 or current != expected_test:
        raise RuntimeError('A regra atual mudou desde o teste; não vou sobrescrevê-la.')
    write_atomic(HELPER, original)
    try:
        restart_and_check('1')
    except Exception:
        write_atomic(HELPER, current)
        try:
            run(['systemctl', 'restart', 'waydroid-container.service'])
        except Exception:
            pass
        raise
    print('Regra original restaurada: Waydroid voltou a lxc.no_new_privs=1.')
    print(f'O backup foi preservado em {BACKUP}.')


if os.geteuid() != 0:
    raise SystemExit('Execute pelo atalho gráfico para receber a autorização Polkit.')
if len(sys.argv) != 2 or sys.argv[1] not in {'apply', 'restore'}:
    raise SystemExit('Ação inválida; use os atalhos gráficos aplicar ou reverter.')

try:
    if sys.argv[1] == 'apply':
        apply_test()
    else:
        restore_test()
except Exception as error:
    raise SystemExit(f'Waydroid não alterado com sucesso: {error}')
