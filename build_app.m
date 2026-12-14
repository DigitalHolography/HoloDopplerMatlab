% build_app.m - compile le CLI HoloDoppler en exécutable autonome.
root = fileparts(mfilename('fullpath'));
buildDir = fullfile(root, 'build');

% Nettoyage du dossier de build précédent
if isfolder(buildDir)

    try
        rmdir(buildDir, 's');
        fprintf('Removed existing build directory.\n');
    catch
        warning('Could not remove build directory. Is a file open?');
    end

end

mkdir(buildDir);

% Chemins : racine + tout src/ suffisent pour l'analyse de dépendances
addpath(root, genpath(fullfile(root, 'src')));

% Options de compilation
entry = fullfile(root, 'holodopplercli.m');
buildOpts = compiler.build.StandaloneApplicationOptions(entry);
buildOpts.ExecutableName = 'holodoppler';
buildOpts.OutputDir = buildDir;
buildOpts.Verbose = 'on';
buildOpts.TreatInputsAsNumeric = 'off';

% Icône
logo = fullfile(root, 'src', 'assets', 'holoDopplerLogo.png');

if isfile(logo)
    buildOpts.ExecutableIcon = logo;
else
    warning('Logo file not found (%s). Default icon will be used.', logo);
end

% Fichiers additionnels : version + config par défaut et le JSON qu'elle désigne
cfgDir = fullfile(root, 'src', 'configs');
extra = [string(fullfile(root, 'version.txt')), ...
             string(fullfile(cfgDir, 'CurrentDefault.txt'))];

defaultName = strtrim(readlines(fullfile(cfgDir, 'CurrentDefault.txt')));
defaultJson = fullfile(cfgDir, sprintf('%s.json', defaultName(1)));

if isfile(defaultJson)
    extra(end + 1) = string(defaultJson);
else
    warning('Default config JSON not found: %s', defaultJson);
end

missing = extra(~isfile(extra));

if ~isempty(missing)
    error('build_app:missingAsset', 'Missing file(s): %s', strjoin(missing, ', '));
end

buildOpts.AdditionalFiles = extra;

% Compilation
results = compiler.build.standaloneApplication(buildOpts);
disp(results);
