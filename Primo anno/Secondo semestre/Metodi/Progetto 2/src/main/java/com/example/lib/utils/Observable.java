package com.example.lib.utils;

import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Consumer;

public class Event<T> {

    private Consumer<T> observer;
    private T value;
    private final AtomicBoolean emitted = new AtomicBoolean(false);

    public void subscribe(Consumer<T> observer) {
        this.observer = observer;

        if (emitted.get() && value != null) {
            observer.accept(value);
        }
    }

    public void emit(T v) {
        if (!emitted.compareAndSet(false, true)) {
            return;
        }

        value = v;

        if (observer != null) {
            observer.accept(v);
        }
    }
}