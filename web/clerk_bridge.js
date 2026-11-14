(function () {
  let readyPromise;

  async function ready() {
    if (!readyPromise) {
      readyPromise = (async () => {
        if (!window.Clerk) {
          throw new Error("Clerk SDK did not load.");
        }

        await window.Clerk.load();
        return window.Clerk;
      })();
    }

    return readyPromise;
  }

  function errorMessage(error) {
    return (
      error?.errors?.[0]?.longMessage ||
      error?.errors?.[0]?.message ||
      error?.message ||
      "Authentication failed."
    );
  }

  function requireCurrentUser(clerk, expectedUserId) {
    const user = clerk.user;

    if (!user || user.id !== expectedUserId) {
      throw new Error("The active Clerk user changed. Please sign in again.");
    }

    return user;
  }

  function paceMetadata(user) {
    const pace = user.unsafeMetadata?.pace;
    return pace && typeof pace === "object" ? pace : {};
  }

  function displayNameFor(user) {
    const displayName = paceMetadata(user).profile?.displayName;

    if (typeof displayName === "string" && displayName.trim()) {
      return displayName.trim();
    }

    return user.firstName || user.fullName || "Pace User";
  }

  async function ensureSignedIn(clerk, result) {
    if (result.status !== "complete") {
      throw new Error(
        "Additional authentication is required: " + result.status,
      );
    }

    await clerk.setActive({
      session: result.createdSessionId,
    });

    const userId =
      clerk.user?.id || clerk.session?.user?.id || result.createdUserId;

    if (!userId) {
      throw new Error("Could not retrieve Clerk user ID.");
    }

    return userId;
  }

  window.paceClerk = {
    async currentUserId() {
      const clerk = await ready();
      return clerk.user?.id || null;
    },

    async getToken() {
      const clerk = await ready();
      return (await clerk.session?.getToken()) ?? null;
    },

    async currentEmail() {
      const clerk = await ready();

      return clerk.user?.primaryEmailAddress?.emailAddress || "";
    },

    async currentName() {
      const clerk = await ready();

      return clerk.user ? displayNameFor(clerk.user) : "Pace User";
    },

    async currentPaceSettings(expectedUserId) {
      const clerk = await ready();
      const user = requireCurrentUser(clerk, expectedUserId);
      const pace = paceMetadata(user);

      return JSON.stringify({
        userId: user.id,
        displayName: displayNameFor(user),
        email: user.primaryEmailAddress?.emailAddress || "",
        themeKey: pace.preferences?.themeKey ?? null,
      });
    },

    async updateDisplayName(expectedUserId, displayName) {
      const clerk = await ready();
      const user = requireCurrentUser(clerk, expectedUserId);
      const normalizedName = displayName.trim();

      if (!normalizedName) {
        throw new Error("Display name cannot be empty.");
      }

      await user.updateMetadata({
        unsafeMetadata: {
          pace: {
            schemaVersion: 1,
            profile: {
              displayName: normalizedName,
            },
          },
        },
      });
    },

    async updateThemeKey(expectedUserId, themeKey) {
      const clerk = await ready();
      const user = requireCurrentUser(clerk, expectedUserId);

      await user.updateMetadata({
        unsafeMetadata: {
          pace: {
            schemaVersion: 1,
            preferences: {
              themeKey: themeKey,
            },
          },
        },
      });
    },

    async login(email, password) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signIn) {
          throw new Error("Clerk sign-in is unavailable.");
        }

        const result = await clerk.client.signIn.create({
          identifier: email,
          password: password,
        });

        return await ensureSignedIn(clerk, result);
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    async register(name, email, password) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signUp) {
          throw new Error("Clerk sign-up is unavailable.");
        }

        await clerk.client.signUp.create({
          firstName: name,
          emailAddress: email,
          password: password,
        });

        await clerk.client.signUp.prepareEmailAddressVerification({
          strategy: "email_code",
        });

        return "verification_required";
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    async verifyEmail(code) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signUp) {
          throw new Error("Clerk sign-up is unavailable.");
        }

        const result =
          await clerk.client.signUp.attemptEmailAddressVerification({
            code: code,
          });

        return await ensureSignedIn(clerk, result);
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    async logout() {
      const clerk = await ready();
      await clerk.signOut();
    },
  };
})();
