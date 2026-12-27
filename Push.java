package com.godot.game;

import com.google.firebase.messaging.FirebaseMessaging;

/** Gives the game this phone's notification token. */
public class Push {
    private static volatile String token = "";

    public static String token() {
        if (token.isEmpty()) {
            FirebaseMessaging.getInstance().getToken().addOnSuccessListener(value -> token = value);
        }
        return token;
    }
}
