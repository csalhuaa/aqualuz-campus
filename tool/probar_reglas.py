"""Comprueba las reglas de Firestore contra los emuladores locales.

Uso, desde la carpeta del proyecto:
    firebase emulators:exec --only auth,firestore "python tool/probar_reglas.py"
"""
import base64
import json
import os
import sys
import urllib.error
import urllib.request

PROYECTO = os.environ.get('GCLOUD_PROJECT', 'aqualuz-campus')
AUTH = 'http://' + os.environ.get('FIREBASE_AUTH_EMULATOR_HOST', '127.0.0.1:9099')
BASE = 'http://' + os.environ.get('FIRESTORE_EMULATOR_HOST', '127.0.0.1:8080')
DOCS = f'{BASE}/v1/projects/{PROYECTO}/databases/(default)/documents'


def pedir(url, datos=None, token=None, metodo=None):
    cabeceras = {'Content-Type': 'application/json'}
    if token:
        cabeceras['Authorization'] = f'Bearer {token}'
    cuerpo = None if datos is None else json.dumps(datos).encode()
    solicitud = urllib.request.Request(url, cuerpo, cabeceras, method=metodo)
    try:
        with urllib.request.urlopen(solicitud) as respuesta:
            return respuesta.status, json.load(respuesta)
    except urllib.error.HTTPError as error:
        return error.code, None


def sesion_anonima():
    _, datos = pedir(
        f'{AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo',
        {'returnSecureToken': True},
    )
    return datos['idToken'], datos['localId']


def valor(v):
    if v is None:
        return {'nullValue': None}
    if isinstance(v, str) and v.endswith('Z'):
        return {'timestampValue': v}
    return {'stringValue': v}


def documento(**campos):
    return {'fields': {k: valor(v) for k, v in campos.items()}}


def incidencia(uid, **cambios):
    datos = dict(
        tipo='fugaAgua',
        zona='laboratorios',
        detalleLugar='Baño del segundo piso',
        gravedad='alta',
        descripcion='El caño no cierra y gotea',
        estado='pendiente',
        fechaReporte='2026-12-01T10:00:00Z',
        fechaAtencion=None,
        reportadoPor=uid,
    )
    datos.update(cambios)
    return documento(**datos)


fallas = 0


def esperar(nombre, estado, permitido):
    global fallas
    correcto = (estado == 200) if permitido else (estado == 403)
    fallas += not correcto
    print(f"{'OK   ' if correcto else 'FALLA'} {nombre} (HTTP {estado})")


persona, uid = sesion_anonima()
jefa, uid_jefa = sesion_anonima()
# "Bearer owner" salta las reglas: equivale a crear el documento en la consola.
pedir(f'{DOCS}/responsables?documentId={uid_jefa}', {'fields': {}}, 'owner')


def crear(nombre, datos, permitido, token=persona):
    estado, _ = pedir(f'{DOCS}/incidencias?documentId={nombre}', datos, token)
    esperar(f'crear {nombre}', estado, permitido)


def modificar(nombre, datos, permitido, token):
    estado, _ = pedir(f'{DOCS}/incidencias/uno', datos, token, 'PATCH')
    esperar(nombre, estado, permitido)


crear('sin-sesion', incidencia(uid), False, token=None)
crear('uno', incidencia(uid), True)
crear('a-nombre-ajeno', incidencia('otra-persona'), False)
crear('ya-atendida', incidencia(uid, estado='atendida', fechaAtencion='2026-12-01T11:00:00Z'), False)
crear('detalle-corto', incidencia(uid, detalleLugar='ab'), False)
crear('descripcion-larga', incidencia(uid, descripcion='a' * 301), False)
crear('zona-inventada', incidencia(uid, zona='luna'), False)
crear('campo-extra', incidencia(uid, extra='x'), False)

esperar('leer con sesión', pedir(f'{DOCS}/incidencias/uno', token=persona)[0], True)
esperar('leer sin sesión', pedir(f'{DOCS}/incidencias/uno')[0], False)

atendida = incidencia(uid, estado='atendida', fechaAtencion='2026-12-02T10:00:00Z')
modificar('quien reporta no cambia el estado', atendida, False, persona)
modificar('responsable atiende', atendida, True, jefa)
modificar('atendida sin fecha', incidencia(uid, estado='atendida'), False, jefa)
modificar('no se cambia el autor', incidencia(uid_jefa), False, jefa)
modificar('no se cambia la fecha de reporte', incidencia(uid, fechaReporte='2026-11-01T10:00:00Z'), False, jefa)

esperar('nadie borra', pedir(f'{DOCS}/incidencias/uno', token=jefa, metodo='DELETE')[0], False)
esperar(
    'nadie se hace responsable',
    pedir(f'{DOCS}/responsables?documentId={uid}', {'fields': {}}, persona)[0],
    False,
)



def con_foto(nombre, permitido, *, bytes_foto=1000, autor=uid, foto=True, reporte=True):
    raiz = f'projects/{PROYECTO}/databases/(default)/documents'
    escrituras = []
    if reporte:
        datos = incidencia(autor)
        datos['fields']['tieneFoto'] = {'booleanValue': True}
        escrituras.append({'update': {'name': f'{raiz}/incidencias/{nombre}', **datos}})
    if foto:
        contenido = base64.b64encode(bytes(bytes_foto)).decode()
        escrituras.append({'update': {
            'name': f'{raiz}/fotos/{nombre}',
            'fields': {'datos': {'bytesValue': contenido}},
        }})
    estado, _ = pedir(f'{DOCS}:commit', {'writes': escrituras}, persona)
    esperar(f'foto: {nombre}', estado, permitido)


con_foto('con-reporte', True)
con_foto('demasiado-grande', False, bytes_foto=701 * 1024)
con_foto('anunciada-sin-foto', False, foto=False)
con_foto('suelta', False, reporte=False)
con_foto('uno', False, reporte=False)
con_foto('autor-ajeno', False, autor='otra-persona')
esperar('leer foto con sesión', pedir(f'{DOCS}/fotos/con-reporte', token=persona)[0], True)
esperar('leer foto sin sesión', pedir(f'{DOCS}/fotos/con-reporte')[0], False)
esperar(
    'nadie borra fotos',
    pedir(f'{DOCS}/fotos/con-reporte', token=jefa, metodo='DELETE')[0],
    False,
)

print(f'{fallas} fallas')
sys.exit(1 if fallas else 0)
