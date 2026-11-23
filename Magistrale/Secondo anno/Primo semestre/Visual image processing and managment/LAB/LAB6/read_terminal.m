clc;
clear;
close all;

% Start logging
diary('output.txt');
diary on;

% Esegui il tuo script
run('script.m');

% Stop logging
diary off;