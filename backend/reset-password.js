// Réinitialise le mot de passe : efface le mot de passe et les sessions.
// Les dépenses et les récurrents ne sont pas touchés.
// Usage : docker compose exec app node reset-password.js
import db from "./db.js";

db.transaction(() => {
  db.prepare("DELETE FROM sessions").run();
  db.prepare("DELETE FROM utilisateur").run();
})();
db.close();

console.log("Mot de passe réinitialisé. Ouvrez Dépensio maintenant pour en définir un nouveau.");
