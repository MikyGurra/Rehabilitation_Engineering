function label= get_movement_label(sig_comment)

tokens = regexp(sig_comment, 'segment:\s*(\w+).*joint:\s*(\w+).*movement:\s*(\w+)', 'tokens');

if ~isempty(tokens)
    segment= tokens{1}{1};
    joint_label = tokens{1}{2};   %
    movement_label = tokens{1}{3};   % 'flex_ext'
    label    = [segment '_' joint_label '_' movement_label]; % 'wrist_flex_ext'
else
    label = 'unknown';
end
end