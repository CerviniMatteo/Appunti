package com.example.lib.utils;

import java.util.function.Consumer;

public class Observable<T> {

    private Consumer<T> listener;
    private T value;

    public void subscribe(Consumer<T> listener) {
        this.listener = listener;
    }

    public void set(T value) {
        this.value = value;

        if (listener != null) {
            listener.accept(value);
        }
    }

    public T get() {
        return value;
    }
}