// Creates the first admin and a customer on a real Firebase project.
//
//   cd functions
//   GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json \
//     node scripts/create-accounts.mjs <project-id>
//
// Emails and passwords come from functions/accounts.local.json, which git ignores. Copy
// accounts.example.json to start. Running it again resets both passwords to the ones in the file.

import { readFileSync } from "node:fs";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

const projectId = process.argv[2];
if (!projectId) {
  console.error("Say which project: node scripts/create-accounts.mjs <project-id>");
  process.exit(1);
}

const accounts = JSON.parse(readFileSync(new URL("../accounts.local.json", import.meta.url), "utf8"));
for (const role of ["admin", "customer"]) {
  const a = accounts[role];
  if (!a?.email || !a?.name || !(a?.password?.length >= 12)) {
    console.error(`accounts.local.json: "${role}" needs a name, an email and a password of 12 characters or more.`);
    process.exit(1);
  }
}
if (accounts.admin.email.toLowerCase() === accounts.customer.email.toLowerCase()) {
  console.error("accounts.local.json: the admin and the customer need different emails.");
  process.exit(1);
}

initializeApp({ projectId });
const auth = getAuth();
const db = getFirestore();

for (const role of ["admin", "customer"]) {
  const { name, email, password, phone = "" } = accounts[role];
  const existing = await auth.getUserByEmail(email).catch((e) => {
    if (e.code === "auth/user-not-found") return null;
    throw e;
  });
  const user = existing
    ? await auth.updateUser(existing.uid, { password, displayName: name })
    : await auth.createUser({ email, password, displayName: name });

  const ref = db.doc(`users/${user.uid}`);
  if ((await ref.get()).exists) {
    await ref.update({ role });
  } else {
    // The same fields the app writes when someone registers (AppUser.toNewCustomerMap).
    await ref.set({
      name,
      phone,
      email,
      role,
      isBlocked: false,
      orderCount: 0,
      fcmTokens: [],
      createdAt: FieldValue.serverTimestamp(),
    });
  }
  console.log(`${existing ? "Updated" : "Created"} ${role}: ${email}`);
}
