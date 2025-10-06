% =======================================
% Level 3 Course Selection System - Final Version
% =======================================

% --- Facts: course(category, code, name, credits, semester) -------------------------

% Continuing Education (8)
course(8, cye3200, 'Mathematics for Chemistry and Biology', 2, '1 & 2').
course(8, lee3410, 'English for Academic Purpose (EAP)', 4, '1').
course(8, cse3213, 'Information & Communication Technology (ICT)', 2, '1').
course(8, ade3200, 'Applied Calculus I', 2, '1').
course(8, fde3021, 'Empowering for Independent Learning (EfIL)', 2, '1 & 2').

% Compulsory Open Electives (9)
course(9, llu3261, 'Understanding Law', 2, '1').
course(9, osu3208, 'Managing Your Work and People', 2, '1').
course(9, dsu3298, 'Introduction to Sri Lankan Society', 2, '2').
course(9, fnu3200, 'Ethics in Science and Technology', 2, '1').
course(9, fnu3201, 'Communication Skills', 2, '1').
course(9, adu3218, 'Basic Statistics', 2, '1').

% Main Subjects (1–7)
% Botany (1)
course(1, byu3500, 'Diversity of Plants', 5, '1 & 2').
course(1, byu3301, 'Organisation of Cells & Plant Biochemistry', 3, '1').

% Chemistry (2)
course(2, cyu3300, 'Basic Principles of Chemistry I', 3, '1').
course(2, cyu3201, 'Basic Principles of Chemistry II', 2, '2').
course(2, cyu3302, 'Basic Practical Chemistry', 3, '2').

% Physics (3)
course(3, phu3300, 'General & Thermal Physics', 3, '1 & 2').
course(3, phu3301, 'Basic Electromagnetism', 3, '1').
course(3, phu3202, 'Waves in Physics', 2, '2').

% Zoology (4)
course(4, zyu3500, 'Animal Life and Diversity', 5, '1 & 2').
course(4, zyu3301, 'Biogeography', 3, '2').

% Applied Mathematics (5)
course(5, adu3300, 'Vector Algebra', 3, '1').
course(5, adu3201, 'Basic Statistics', 2, '1').
course(5, adu3302, 'Differential Equations', 3, '2').

% Pure Mathematics (6)
course(6, peu3300, 'Mathematical Logic & Proofs', 3, '1').
course(6, peu3301, 'Foundation of Mathematics', 3, '1 & 2').
course(6, peu3202, 'Vector Spaces', 2, '2').

% Computer Science (7)
course(7, csu3200, 'Introduction to Computer Programming', 2, '1').
course(7, csu3301, 'Database Design & Implementation', 3, '1').
course(7, csu3302, 'Data Structures & Algorithms', 3, '2').

% --- Helper Predicates ---------------------------------------------------

print_courses(Category) :-
    format("~nAvailable courses in category ~w:~n", [Category]),
    forall(course(Category, Code, Name, Credits, Sem),
           format("~w - ~w (~w credits, Semester: ~w)~n",[Code, Name, Credits, Sem])).

course_exists(Category, Code) :- course(Category, Code, _, _, _).

sum_credits([], _, 0).
sum_credits([Code|Rest], Category, Sum) :-
    course(Category, Code, _, C, _),
    sum_credits(Rest, Category, RestSum),
    Sum is C + RestSum.

% --- Display subjects ---
display_subjects :-
    write('Available main subjects:'), nl,
    write('1 - Botany'), nl,
    write('2 - Chemistry'), nl,
    write('3 - Physics'), nl,
    write('4 - Zoology'), nl,
    write('5 - Applied Mathematics'), nl,
    write('6 - Pure Mathematics'), nl,
    write('7 - Computer Science'), nl.

allowed_subjects([1,2,3,4,5,6,7]).

% --- Select exactly 3 main subjects ---
select_main_subjects(MainSubjects) :-
    allowed_subjects(Allowed),
    display_subjects,
    collect_subject_numbers(Allowed, [], MainSubjects).

collect_subject_numbers(Allowed, Acc, MainSubjects) :-
    length(Acc, N),
    ( N = 3 ->
        reverse(Acc, MainSubjects)
    ;
        write('Enter subject number: '),
        catch(
            read_line_to_string(user_input, SStr),
            _, ( write('Invalid input. Enter a number.'), nl, collect_subject_numbers(Allowed, Acc, MainSubjects) )
        ),
        ( number_string(Subj, SStr),
          member(Subj, Allowed),
          \+ member(Subj, Acc) ->
            collect_subject_numbers(Allowed, [Subj|Acc], MainSubjects)
        ;
            write('Invalid or duplicate subject. Try again.'), nl,
            collect_subject_numbers(Allowed, Acc, MainSubjects)
        )
    ).

% --- Interactive course selection ---
collect_courses(Category, SelectedCourses, TotalCredits) :-
    collect_courses(Category, [], SelectedCourses, 0, TotalCredits).

collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits) :-
    length(Acc, NumCourses),
    ( Category = 9 ->
        format("Courses selected: ~w/3~n", [NumCourses])
    ; true
    ),
    print_courses(Category),

    nl, write('-------------------------------------------------------------------'), nl,
    write('Currently selected courses:'), nl,
    forall(member(C, Acc),
           (course(Category,C,Name,Credits,Sem),
            format("~w - ~w (~w credits, Semester: ~w)~n",[C,Name,Credits,Sem]))),
    
    ( Category = 9, NumCourses >= 3 ->
        write('Maximum of 3 open electives reached. Enter "remove" to remove, or "done" to finish: ')
    ;
        write('Enter course code to add, "remove" to remove, or "done" to finish: ')
    ),

    catch(
        read_line_to_string(user_input, Input),
        _, ( write('Invalid input. Try again.'), nl, collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits) )
    ),
    ( Input = "done" ->
        FinalCourses = Acc,
        TotalCredits = AccCredits
    ; Input = "remove" ->
        write('Enter course code to remove: '),
        catch(
            read_line_to_string(user_input, RemoveInput),
            _, ( write('Invalid input.'), nl, collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits) )
        ),
        atom_string(RemoveCode, RemoveInput),
        ( select(RemoveCode, Acc, NewAcc) ->
            sum_credits(NewAcc, Category, NewCredits),
            write('Course removed!'), nl,
            collect_courses(Category, NewAcc, FinalCourses, NewCredits, TotalCredits)
        ;
            write('Course not found in selection.'), nl,
            collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits)
        )
    ;
        atom_string(CodeAtom, Input),
        length(Acc, CurrentNum),
        ( Category = 9, CurrentNum >= 3 ->
            write('Maximum of 3 open electives reached. Cannot add more courses.'), nl,
            write('Use "remove" to remove a course first, or "done" to finish.'), nl,
            collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits)
        ; course_exists(Category, CodeAtom), \+ member(CodeAtom, Acc) ->


            append(Acc, [CodeAtom], NewAcc),
            sum_credits(NewAcc, Category, NewCredits),
            course(Category, CodeAtom, Name, Credits, Sem),
            format("Added ~w - ~w (~w credits, Semester: ~w).~n", [CodeAtom, Name, Credits, Sem]),
            collect_courses(Category, NewAcc, FinalCourses, NewCredits, TotalCredits)
        ;
            write('Invalid or duplicate course code. Try again.'), nl,
            collect_courses(Category, Acc, FinalCourses, AccCredits, TotalCredits)
        )
    ).

% --- Select courses for main subjects ---
select_subject_courses([], 0, []).
select_subject_courses([Cat|Rest], Total, AllSelected) :-
    format("=== Select courses for category ~w ===~n", [Cat]),
    collect_courses(Cat, Selected, _TotalCat),
    select_subject_courses(Rest, RestSum, RestSelected),
    sum_credits(Selected, Cat, SumCat),
    Total is SumCat + RestSum,
    append(Selected, RestSelected, AllSelected).

% --- Determine CE courses based on questions ---
determine_ce(MainSubjects, CEList) :-
    % Mathematics for Chemistry & Biology
    write('Have you done Mathematics for GCE A/L? (yes/no): '),
    read_line_to_string(user_input, MathAns),
    ( MathAns = "no" -> CE1 = [cye3200] ; CE1 = [] ),

    % English for Academic Purpose
    write('Did you do GCE A/L in Tamil or Sinhala medium? (yes/no): '),
    read_line_to_string(user_input, Lang),
    ( Lang = "yes" -> CE2 = [lee3410] ; CE2 = [] ),

    % ICT
    write('Did you do IT for GCE A/L? (yes/no): '),
    read_line_to_string(user_input, IT),
    ( IT = "no" -> CE3 = [cse3213] ; CE3 = [] ),

    % ADE3200 for Applied Maths students not doing Pure Maths
    ( member(5, MainSubjects), \+ member(6, MainSubjects) -> CE4 = [ade3200] ; CE4 = [] ),

    % EfIL for all
    CE5 = [fde3021],

    append([CE1,CE2,CE3,CE4,CE5], CEList).

% --- Display all selected courses ---
display_final_selection(OEList, MainSubjectsCourses, CEList) :-
    nl, write('-------------------------------------------------------------------'), nl,
    write('=== Your Selected Courses ==='), nl,
    write('--- Open Electives ---'), nl,
    forall(member(C, OEList),
           ( course(9,C,Name,Credits,Sem),
             format("~w - ~w (~w credits, Semester: ~w)~n",[C,Name,Credits,Sem]) )),
    nl, write('-------------------------------------------------------------------'), nl,
    write('--- Main Subjects ---'), nl,
    forall(member(C, MainSubjectsCourses),
           ( course(_,C,Name,Credits,Sem),
             format("~w - ~w (~w credits, Semester: ~w)~n",[C,Name,Credits,Sem]) )),
    nl, write('-------------------------------------------------------------------'), nl,
    ( CEList \= [] ->
        write('--- Continuing Education Courses ---'), nl,
        forall(member(C, CEList),
               ( course(8,C,Name,Credits,Sem),
                 format("~w - ~w (~w credits, Semester: ~w)~n",[C,Name,Credits,Sem]) )),
        nl, write('-------------------------------------------------------------------'), nl
    ; true ).

% --- Final review loop ---

final_review_loop(OEList, MainSubjectsCourses, MainSubjects) :-
    determine_ce(MainSubjects, CEList),
    display_final_selection(OEList, MainSubjectsCourses, CEList),
    write('Do you want to restart or end counselling? (restart/end): '),
    read_line_to_string(user_input, Choice),
    ( Choice = "end" ->
        write('Counselling ended. Thank you!'), nl
    ; Choice = "restart" ->
        write('Restarting program...'), nl, nl,
        start
    ;
        write('Invalid choice. Please enter "restart" or "end".'), nl,
        final_review_loop(OEList, MainSubjectsCourses, MainSubjects)
    ).

% --- Minimum credits check loop ---
check_min_credits(TotalCredits, OEList, MainSubjectsCourses, MainSubjects) :-
    ( TotalCredits >= 24 ->
        final_review_loop(OEList, MainSubjectsCourses, MainSubjects)
    ;
        Required is 24 - TotalCredits,
        format('You have ~w credits. You need at least ~w more credits (minimum 24 total).~n', [TotalCredits, Required]),
        write('Please restart and select more courses.'), nl,
        write('Type "restart" to begin again: '),
        read_line_to_string(user_input, Choice),
        ( Choice = "restart" ->
            write('Restarting program...'), nl, nl,
            start
        ;
            write('Invalid choice. Please type "restart".'), nl,
            check_min_credits(TotalCredits, OEList, MainSubjectsCourses, MainSubjects)
        )
    ).

% --- Start Program ---
start :-
    write('Enter your index number: '), read_line_to_string(user_input, _Index),
    write('Enter your level: '), read_line_to_string(user_input, LStr),
    catch(number_string(Level, LStr), _, ( write('Invalid level input.'), nl, fail )),
    ( Level =:= 3 ->
        write('Minimum number of credits at Level 3 is 24.'), nl,
        select_main_subjects(MainSubjects),
        write('--- Compulsory Open Electives ---'), nl,
        write('Maximum number of Open Electives is 3.'), nl,
        collect_courses(9, OEList, NewOECredits),
        select_subject_courses(MainSubjects, MSCredits, MainSubjectsCourses),
        TotalCredits is NewOECredits + MSCredits,
        check_min_credits(TotalCredits, OEList, MainSubjectsCourses, MainSubjects)
    ;
        write('Only Level 3 supported in this demo.'), nl
    ).
