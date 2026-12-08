# Administrer I2P+

Le routeur se gère entièrement depuis sa propre console web. Le SSO de YunoHost
garde la porte — en arrivant par le portail, la console n'exige pas de second
mot de passe.

## Premiers pas après l'installation

1. Ouvrez la console et vérifiez la **page d'état**.
   - **Network: OK** — les pairs vous atteignent. Terminé.
   - **Firewalled** — le port de pair n'est pas joignable de l'extérieur ;
     voir les Ports ci-dessous.
2. Vérifiez éventuellement *Config → Router manager* pour les limites de
   bande passante et le rôle de relais.

## Ports

| Usage | Port | Notes |
|---|---|---|
| Transport de pairs | `__PORT_EXT__` (TCP **et** UDP) | Doit être redirigé sur votre routeur, sinon la console affiche *Firewalled* et le relais contribue bien moins. |
| Console | boucle locale uniquement | Jamais exposée directement ; accessible uniquement via le proxy nginx protégé par le SSO. |

## Réglages courants (dans la console)

- **Limites de bande passante et rôle de relais** — *Config → Router
  manager*. Ce paquet active le *floodfill* (rôle de partage de noms/bases de
  données) par défaut ; décochez-le pour un simple relais. Toute modification
  exige un redémarrage du routeur — la console propose un bouton de
  redémarrage.
- **Verbosité des journaux** — *Logs & log settings* se règle par journal. Le
  journal systemd conserve la sortie du processus : `journalctl -u __APP__`.

## Mises à jour

Le **mechanisme de mise à jour du routeur est délibérément désactivé** : le
paquet épingle une version deb d'I2P+ issue des releases GitHub amont, et les
mises à jour arrivent quand vous mettez l'application à jour vers une version
de paquet épinglant une release plus récente. N'utilisez pas le « update now »
de la console — il écraserait les fichiers de la distribution gérés par le
paquet et casserait l'installation.

## Données et identité

L'identité du routeur (clés, netDB, configuration) se trouve dans le
répertoire de données de l'application et est incluse dans les sauvegardes
YunoHost. Restaurer une sauvegarde préserve donc la même identité de routeur
et sa réputation accumulée. La distribution Java elle-même n'est pas
sauvegardée — elle est retéléchargée à la restauration.

## Dépannage

| Symptôme | Cause et correctif |
|---|---|
| La console affiche **Firewalled** | Le port de pair `__PORT_EXT__` (TCP+UDP) n'est pas redirigé sur votre routeur, ou l'enregistrement DNS du domaine est proxifié par Cloudflare (doit être DNS-only pour les ports bruts). |
| I2PSnark (interface de torrent) signale *« Configured i2psnark directory ... does not exist »* | Sa configuration par application contient un chemin absolu périmé. La valeur correcte est relative : `i2psnark.dir=i2psnark` dans `i2psnark.config.d/i2psnark.config` du répertoire de données. Redémarrez le routeur après édition. |
| Routeur lent après le démarrage | Normal au premier démarrage : il effectue une vaste revérification de la netDB ; surveillez `journalctl -u __APP__`. |
| Routeur non démarré | `systemctl status __APP__` ; l'unité redémarre seule en cas d'échec (exit 143 à l'arrêt = arrêt propre de la JVM, pas une erreur). |
| L'interface d'admin « Move the app to a different URL » accepte du texte après le `/` | La console utilise des URL absolues, donc cette application ne fonctionne qu'à la **racine d'un domaine** — le champ chemin reste vide par conception. Le déplacement vers un autre domaine (racine) fonctionne ; tout chemin au-delà de `/` est rejeté par le script change-url de l'application et rien n'est déplacé. |

## Tunnels clients (proxys eepsite)

Par conception, ce paquet ne déploie qu'un jeu minimal de clients relais : la
console du routeur plus le pont SAM, rien d'autre — pas de proxy HTTP/SOCKS,
pas d'eepsite. Le **pont SAM est activé par défaut sur `127.0.0.1:7656`** afin
que les applications locales (qBittorrent I2P, autres clients SAM) fonctionnent
sans étape manuelle ; les valeurs par défaut du paquet enregistrent le client
SAMBridge avec `startOnLoad=false`, et les scripts d'installation/mise à jour
le basculent à `true` dans
`clients.config.d/01-net.i2p.sam.SAMBridge-clients.config` (édité pendant
l'arrêt du routeur). Pour le désactiver, mettez `startOnLoad=false` dans ce
fichier et redémarrez, ou basculez-le depuis la page de configuration des
clients de la console. Les tunnels clients s'ajoutent via le *Hidden Services
Manager* de la console (I2P tunnels → Create) ; ils sont stockés dans
`i2ptunnel.config.d/` du répertoire de données, survivent donc aux mises à
jour et sont inclus dans les sauvegardes de l'application. Valeurs amont par
défaut si vous recréez les proxys à la main : proxy HTTP 4444, proxy HTTPS
4445, SAM 7656, eepsite 7658. Quand les applications de routeur `i2pd` ou
`java_i2p` tournent sur le même serveur, les deux prennent SAM 7656 par défaut
et celui installé en second bascule automatiquement sur 7666 — lisez la valeur
réelle avec `yunohost app setting i2pplus port_sam`.
