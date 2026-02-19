%Function to extract information about segment, joint and movement
%function task = parse_comment(comment_line)
%
%Input:
% comment: string. this is the comment specofied for the signal in the .xml file
%               Format for the comments:
%               <comments> segment: [segment (segment)*]; joint: [joint (joint)*]; movement: [movement]; [free_comments]</comments>
%
%Output:
%   tesk:   structure with the following fields:
%                   segment: cell array with the list of segments involved in
%                  the movement
%                   joints: cell array wih the joints involved in the
%                   movement
%                   movement: cell array with the movement executed
%
%author: Nicolò Celadon, Marco Gazzoni
%date: 18-04-2012
%

function task = parse_comment(comment)

%INormation to extract
infos= {'segment'; 'joint'; 'movement'}

for i_info=1:length(infos)
    %Extract the segments
    s = regexp(comment, [infos{i_info} ':\s*(\w+\s*(\w+\s*)*);'], 'tokens');
    singles= textscan(s{1}{1},'%s');
    task.(infos{i_info})= singles{1};
end


