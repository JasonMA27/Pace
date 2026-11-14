
(function () {
  let readyPromise;

  // Remember me storage keys
  const REMEMBER_KEY = "pace_remember_me";
  const SESSION_KEY = "pace_session_login";

  // Initialize Clerk
  async function ready() {
    if (!readyPromise) {
      readyPromise = (async () => {
        if (!window.Clerk) {
          throw new Error("Clerk SDK did not load.");
        }

        await window.Clerk.load();
        return window.Clerk;
      })().catch((error) => {
        readyPromise = undefined;
        throw error;
      });
    }

    return readyPromise;
  }

  // Convert Clerk errors into readable messages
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

  // Save Remember me preference
  function saveRememberPreference(remember) {
    if (remember) {
      localStorage.setItem(REMEMBER_KEY, "true");
    } else {
      localStorage.removeItem(REMEMBER_KEY);
    }

    sessionStorage.setItem(SESSION_KEY, "true");
  }

  // Remove Remember me preference
  function clearRememberPreference() {
    localStorage.removeItem(REMEMBER_KEY);
    sessionStorage.removeItem(SESSION_KEY);
  }

  // Determine whether Pace should restore the login
  function shouldRestoreSession() {
    return (
      localStorage.getItem(REMEMBER_KEY) === "true" ||
      sessionStorage.getItem(SESSION_KEY) === "true"
    );
  }

  // Complete Clerk authentication
  async function ensureSignedIn(clerk, result) {
    if (result.status !== "complete") {
      throw new Error(
        "Additional authentication is required: " + result.status
      );
    }

    await clerk.setActive({
      session: result.createdSessionId,
    });

    const userId =
      clerk.user?.id ||
      clerk.session?.user?.id ||
      result.createdUserId;

    if (!userId) {
      throw new Error("Could not retrieve Clerk user ID.");
    }

    return userId;
  }

  window.paceClerk = {

    // Get currently authenticated user
    async currentUserId() {
      const clerk = await ready();

      return clerk.user?.id || null;
    },

    // Restore the user only when Remember me or
    // the current browser session allows it
    async restoreUserId() {
      if (!shouldRestoreSession()) {
        return null;
      }

      const clerk = await ready();

      return clerk.user?.id || null;
    },

    // Get Clerk authentication token
    async getToken() {
      const clerk = await ready();

      return (await clerk.session?.getToken()) ?? null;
    },

    async getPowerSyncToken() {
  const clerk = await ready();

  if (!clerk.session) {
    return null;
  }

  return (await clerk.session.getToken({
    template: "powersync",
  })) ?? null;
},

    // Get authenticated user's email
    async currentEmail() {
      const clerk = await ready();

      return clerk.user?.primaryEmailAddress?.emailAddress || "";
    },

    // Get authenticated user's name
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

    // Login with email and password
    async login(email, password, remember) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signIn) {
          throw new Error("Clerk sign-in is unavailable.");
        }

        const result = await clerk.client.signIn.create({
          identifier: email,
          password: password,
        });

        const userId = await ensureSignedIn(clerk, result);

        saveRememberPreference(remember === true);

        return userId;
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    // Register a new account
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

    // Verify email during registration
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

        const userId = await ensureSignedIn(clerk, result);

        // Keep registration session active in this tab
        saveRememberPreference(false);

        return userId;
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    // STEP 1: Request password reset email
    async requestPasswordReset(email) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signIn) {
          throw new Error("Clerk sign-in is unavailable.");
        }

        await clerk.client.signIn.create({
          strategy: "reset_password_email_code",
          identifier: email,
        });

        return "code_sent";
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    // STEP 2: Verify code and set new password
    async confirmPasswordReset(code, newPassword) {
      const clerk = await ready();

      try {
        if (!clerk.client?.signIn) {
          throw new Error("Clerk sign-in is unavailable.");
        }

        const result =
          await clerk.client.signIn.attemptFirstFactor({
            strategy: "reset_password_email_code",
            code: code,
            password: newPassword,
          });

        if (result.status === "complete") {
          await ensureSignedIn(clerk, result);

          // Keep the recovery session temporary
          saveRememberPreference(false);

          return "complete";
        }

        if (result.status === "needs_second_factor") {
          throw new Error(
            "Additional verification is required. " +
            "Please complete recovery through Clerk."
          );
        }

        throw new Error(
          "Password reset is not complete: " + result.status
        );
      } catch (error) {
        throw new Error(errorMessage(error));
      }
    },

    // Log out
    async logout() {
      const clerk = await ready();

      await clerk.signOut();

      clearRememberPreference();
    },
  };
})();
